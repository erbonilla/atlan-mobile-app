import { createClubSession } from './club';
import { addDays, startOfDay } from './days';
import { meters } from './measures';
import { planSession } from './session-plan';
import { complete, createRun, finish, isResting, skip, start, summarize } from './session-run';
import { applySwap, proposeSwap } from './session-swap';
import {
  completedDistance,
  completedDuration,
  coversDate,
  createSession,
  isRecorded,
  isStartable,
  sessionOn,
  type Session,
  type TrainingWeek,
} from './training';
import {
  createLog,
  parseLog,
  recordedPastWeeks,
  recordRun,
  setSessionState,
  startNewWeekIfNeeded,
} from './training-log';

/** Noon on a fixed Monday, so no test depends on the day it runs. */
const MONDAY = new Date(2026, 10, 2, 12).getTime();
const day = (offset: number) => addDays(MONDAY, offset);

const session = (change: Partial<Session> = {}): Session => ({
  ...createSession({
    date: MONDAY,
    discipline: 'pool',
    title: 'Threshold',
    distance: meters(1000),
    estimatedDuration: 1800,
    intensity: 'threshold',
    blocks: [
      {
        kind: 'mainSet',
        detail: '4 × 250m',
        distance: meters(1000),
        repeats: 4,
        restBetweenReps: 20,
      },
    ],
    targetPace: { seconds: 95, per: meters(100) },
  }),
  ...change,
});

const week = (sessions: Session[], startDate = MONDAY): TrainingWeek => ({
  id: `week-${startDate}`,
  startDate,
  sessions,
  blockIndex: 1,
  blockTotal: 12,
});

/** Completes this many efforts, cutting each rest short, and stops at five minutes. */
function stoppedAfter(efforts: number, of: Session) {
  let run = start(createRun(planSession(of)), MONDAY);
  for (let effort = 0; effort < efforts; effort += 1) {
    run = complete(run, MONDAY);
    if (isResting(run)) run = skip(run, MONDAY);
  }
  const end = MONDAY + 300_000;
  return summarize(finish(run, end), end);
}

describe('saved training', () => {
  test('is the same after a restart', () => {
    const swim = session();
    const log = recordRun(createLog(week([swim])), swim.id, stoppedAfter(2, swim));
    expect(parseLog(JSON.stringify(log))).toEqual(log);
  });

  test.each(['not json', '{}', 'null', '{"version":99,"currentWeek":{"sessions":[]},"pastWeeks":[]}'])(
    'is refused rather than misread: %s',
    (text) => expect(() => parseLog(text)).toThrow()
  );
});

describe('a new week never erases the last one', () => {
  test('a week covers seven days', () => {
    const current = week([]);
    expect(coversDate(current, day(-1))).toBe(false);
    expect(coversDate(current, startOfDay(MONDAY))).toBe(true);
    expect(coversDate(current, day(6))).toBe(true);
    expect(coversDate(current, day(7))).toBe(false);
  });

  test('nothing changes during the week', () => {
    const log = createLog(week([session()]));
    expect(startNewWeekIfNeeded(log, day(6), () => week([]))).toBe(log);
  });

  test('an ended week is kept', () => {
    const finished = week([session({ state: 'completed' })]);
    const next = week([], day(7));
    const log = startNewWeekIfNeeded(createLog(finished), day(7), () => next);
    expect(log.pastWeeks).toEqual([finished]);
    expect(log.currentWeek).toBe(next);
  });
});

describe('Home shows the session that still matters', () => {
  test('one that can be started comes before one that has ended', () => {
    const done = session({ state: 'completed' });
    const open = session();
    expect(sessionOn(week([done, open]), MONDAY)).toBe(open);
    expect(sessionOn(week([done]), MONDAY)).toBe(done);
    expect(sessionOn(week([done]), day(1))).toBeUndefined();
  });

  test('rest and ended sessions cannot be started', () => {
    expect(isStartable(session())).toBe(true);
    expect(isStartable(session({ state: 'inProgress' }))).toBe(true);
    expect(isStartable(session({ state: 'completed' }))).toBe(false);
    expect(isStartable(session({ state: 'skipped' }))).toBe(false);
    expect(isStartable(session({ state: 'swapped' }))).toBe(false);
    expect(isStartable(session({ discipline: 'rest' }))).toBe(false);
  });
});

describe('History counts what was done, not what was planned', () => {
  const recorded = (of: Session, efforts: number) =>
    recordRun(createLog(week([of])), of.id, stoppedAfter(efforts, of)).currentWeek.sessions[0];

  test('stopping early counts only what was completed', () => {
    const result = recorded(session(), 2);
    expect(result.state).toBe('completed');
    expect(completedDistance(result)).toEqual(meters(500));
    expect(completedDuration(result)).toBe(300);
    expect(result.distance).toEqual(meters(1000));
  });

  test('stopping before the first effort ends counts nothing', () => {
    const result = recorded(session(), 0);
    expect(result.state).toBe('skipped');
    expect(completedDistance(result)).toBeUndefined();
    expect(completedDuration(result)).toBe(0);
  });

  test('timed work claims its distance only when it was finished', () => {
    const timed = session({
      discipline: 'run',
      targetPace: undefined,
      blocks: [{ id: 'main', kind: 'mainSet', detail: '2 × 10 min', duration: 1200, repeats: 2 }],
    });
    expect(completedDistance(recorded(timed, 1))).toBeUndefined();
    expect(completedDistance(recorded(timed, 2))).toEqual(timed.distance);
  });

  test("the example week's own results are not the athlete's", () => {
    const swim = session();
    const log = createLog(
      week([
        session({ state: 'completed' }),
        session({ state: 'skipped' }),
        session({ discipline: 'rest' }),
        swim,
      ])
    );
    expect(log.currentWeek.sessions.filter(isRecorded)).toEqual([]);
    const after = recordRun(log, swim.id, stoppedAfter(0, swim));
    expect(after.currentWeek.sessions.filter(isRecorded).map(({ id }) => id)).toEqual([swim.id]);
  });

  test('past weeks show recorded sessions only, newest first', () => {
    const swim = session();
    const clubClass = createClubSession({ weekday: 1, hour: 17, minute: 0 }, day(7));
    let log = createLog(week([session({ state: 'completed' }), swim]));
    log = recordRun(log, swim.id, stoppedAfter(4, swim));
    log = startNewWeekIfNeeded(log, day(7), () => week([clubClass], day(7)));
    log = setSessionState(log, clubClass.id, 'completed');
    log = startNewWeekIfNeeded(log, day(14), () => week([session()], day(14)));
    log = startNewWeekIfNeeded(log, day(21), () => week([], day(21)));

    const ids = recordedPastWeeks(log).map(({ sessions }) => sessions.map(({ id }) => id));
    expect(ids).toEqual([[clubClass.id], [swim.id]]);
    expect(log.pastWeeks).toHaveLength(3);
  });
});

describe('a swap never ends in failure', () => {
  test('accepting keeps the original as swapped and adds a lighter one the next day', () => {
    const original = session();
    const proposal = proposeSwap(original, 'timeConstrained')!;
    const { sessions } = applySwap(week([original]), proposal, 'accepted');
    expect(sessions.map(({ state }) => state)).toEqual(['swapped', 'planned']);
    expect(sessions[1]).toMatchObject({
      date: day(1),
      distance: meters(500),
      estimatedDuration: 900,
      intensity: 'aerobic',
    });
  });

  test('skipping is recorded as skipped, with no catch-up session', () => {
    const original = session();
    const proposal = proposeSwap(original, 'timeConstrained')!;
    const { sessions } = applySwap(week([original]), proposal, 'skipped');
    expect(sessions.map(({ state }) => state)).toEqual(['skipped']);
  });

  test('only a planned session can be swapped', () => {
    expect(proposeSwap(session({ state: 'completed' }), 'timeConstrained')).toBeUndefined();
  });
});
