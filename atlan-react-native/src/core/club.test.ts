import {
  clubTime,
  clubWeek,
  createClubChoice,
  slotTime,
  TIMETABLE,
  whatsAppUrl,
  type ClubChoice,
  type ClubPlan,
} from './club';
import { hasBlock, nextSessionAfter, type ClassSlot, type TrainingWeek } from './training';
import { chooseClasses, createLog, parseLog, setSessionState } from './training-log';

const slot = (weekday: number, hour: number): ClassSlot => ({ weekday, hour, minute: 0 });

function choose(plan: ClubPlan, slots: ClassSlot[]): ClubChoice {
  const choice = createClubChoice(plan, slots);
  if (!choice) throw new Error('Not a valid choice');
  return choice;
}

/** 11 January 2027 is a Monday. */
const MONDAY = clubTime(2027, 1, 11, 9);
const MONDAY_5PM = slot(1, 17);
const WEDNESDAY_5PM = slot(3, 17);
const TIBURON = choose('tiburon', [WEDNESDAY_5PM, MONDAY_5PM]);

const classes = (week: TrainingWeek) => week.sessions.map(({ clubClass }) => clubClass);

describe('the timetable', () => {
  test("matches the club's", () => {
    const days = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    expect(TIMETABLE.map((entry) => `${days[entry.weekday]} ${slotTime(entry)}`)).toEqual([
      'Mon 4:00 p.m.', 'Mon 5:00 p.m.', 'Mon 6:00 p.m.',
      'Tue 7:00 p.m.',
      'Wed 4:00 p.m.', 'Wed 5:00 p.m.', 'Wed 6:00 p.m.',
      'Thu 7:00 p.m.',
      'Fri 4:00 p.m.', 'Fri 5:00 p.m.',
      'Sat 8:30 a.m.', 'Sat 9:30 a.m.',
    ]);
  });

  test('has no Tuesday class before January 2027', () => {
    const tuesday = choose('delfin', [slot(2, 19)]);
    expect(clubWeek(tuesday, clubTime(2026, 12, 26, 9)).sessions).toEqual([]);
    expect(clubWeek(tuesday, MONDAY).sessions.map(({ date }) => date)).toEqual([
      clubTime(2027, 1, 12, 19),
    ]);
  });
});

describe('the week holds exactly what the athlete chose', () => {
  test('two classes for Tiburón', () => {
    const week = clubWeek(TIBURON, MONDAY);
    expect(week.sessions.map(({ date }) => date)).toEqual([
      clubTime(2027, 1, 11, 17),
      clubTime(2027, 1, 13, 17),
    ]);
    expect(classes(week)).toEqual([MONDAY_5PM, WEDNESDAY_5PM]);
    expect(week.sessions.every(({ state, blocks }) => state === 'planned' && !blocks.length)).toBe(true);
    expect(hasBlock(week)).toBe(false);
  });

  test('a choice needs one real class for each weekly session', () => {
    expect(createClubChoice('tiburon', [MONDAY_5PM])).toBeUndefined();
    expect(createClubChoice('delfin', [MONDAY_5PM, WEDNESDAY_5PM])).toBeUndefined();
    expect(createClubChoice('delfin', [slot(1, 6)])).toBeUndefined();
  });

  test('a class that is over is left out, and one under way is not', () => {
    expect(classes(clubWeek(TIBURON, clubTime(2027, 1, 11, 17, 30)))).toHaveLength(2);
    expect(classes(clubWeek(TIBURON, clubTime(2027, 1, 11, 18, 30)))).toEqual([WEDNESDAY_5PM]);
  });

  test('Home can name the next class on a later day', () => {
    const week = clubWeek(TIBURON, MONDAY);
    expect(nextSessionAfter(week, MONDAY)?.clubClass).toEqual(WEDNESDAY_5PM);
    expect(nextSessionAfter(week, clubTime(2027, 1, 14))).toBeUndefined();
  });
});

describe('choosing classes never loses training', () => {
  const sample: TrainingWeek = {
    id: 'sample',
    startDate: MONDAY,
    sessions: [],
    blockIndex: 18,
    blockTotal: 24,
  };

  test('the example week is put away', () => {
    const log = chooseClasses(createLog(sample), TIBURON, MONDAY);
    expect(log.clubChoice).toBe(TIBURON);
    expect(log.currentWeek.sessions).toHaveLength(2);
    expect(log.pastWeeks).toEqual([sample]);
  });

  test('changing classes keeps the ones already recorded', () => {
    let log = chooseClasses(createLog(sample), TIBURON, MONDAY);
    const swum = log.currentWeek.sessions[0];
    log = setSessionState(log, swum.id, 'completed');

    // Still Monday, during the class that was just marked as done.
    const orca = choose('orca', [MONDAY_5PM, WEDNESDAY_5PM, slot(5, 16)]);
    log = chooseClasses(log, orca, clubTime(2027, 1, 11, 17, 45));

    expect(classes(log.currentWeek)).toEqual(orca.slots);
    expect(log.currentWeek.sessions[0]).toMatchObject({ id: swum.id, state: 'completed' });
    expect(log.pastWeeks).toEqual([sample]);
  });

  test('the choice survives a restart', () => {
    const log = chooseClasses(createLog(sample), TIBURON, MONDAY);
    expect(parseLog(JSON.stringify(log))).toEqual(log);
  });
});

test('a WhatsApp message is encoded and says it came from the app', () => {
  const url = new URL(whatsAppUrl('¿Hay clase el lunes & martes?'));
  expect(url.origin + url.pathname).toBe('https://wa.me/50683731111');
  expect(url.searchParams.get('text')).toBe('¿Hay clase el lunes & martes? (APP)');
});
