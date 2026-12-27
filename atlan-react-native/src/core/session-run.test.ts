import { inMeters, kilometers, meters } from './measures';
import { paceZones, zonePace } from './pace-zones';
import {
  DEFAULT_PLAN_OPTIONS,
  effectivePace,
  plannedDistance,
  planSession,
  type PlanOptions,
} from './session-plan';
import {
  adjust,
  complete,
  createRun,
  currentDuration,
  currentStep,
  finish,
  isAdjustable,
  isComplete,
  isResting,
  pause,
  resultingState,
  resume,
  skip,
  start,
  stepBack,
  stepElapsed,
  summarize,
  tick,
  totalElapsed,
} from './session-run';
import { createSession, type Session } from './training';

const T0 = 1_000_000_000;
const after = (seconds: number) => T0 + seconds * 1000;
const PLACEHOLDER_ZONES = paceZones(95, 300);

/** 400 warm-up, 4 × 100 at 1:35 on a 2:00 send-off, 200 cool-down. */
const swim = (change: Partial<Session> = {}): Session => ({
  ...createSession({
    date: T0,
    discipline: 'pool',
    title: 'Threshold · ~30 min',
    distance: meters(1000),
    estimatedDuration: 1800,
    intensity: 'threshold',
    blocks: [
      { kind: 'warmUp', detail: '400m easy', distance: meters(400) },
      { kind: 'mainSet', detail: '4 × 100m at threshold', distance: meters(400), repeats: 4 },
      { kind: 'coolDown', detail: '200m easy', distance: meters(200) },
    ],
    targetPace: { seconds: 95, per: meters(100) },
    sendOff: 120,
  }),
  ...change,
});

const withMainSet = (change: Partial<Session['blocks'][number]>): Session => {
  const session = swim();
  return {
    ...session,
    blocks: session.blocks.map((block) =>
      block.kind === 'mainSet' ? { ...block, ...change } : block
    ),
  };
};

const steps = (session: Session, options?: PlanOptions) => planSession(session, options).steps;
const rests = (session: Session) => steps(session).filter(({ kind }) => kind === 'rest');
const reps = (session: Session, options?: PlanOptions) =>
  steps(session, options).filter(({ kind, blockKind }) => kind === 'work' && blockKind === 'mainSet');

const started = (session = swim(), options?: PlanOptions) =>
  start(createRun(planSession(session, options)), T0);

const MANUAL: PlanOptions = { ...DEFAULT_PLAN_OPTIONS, autoAdvanceWork: false };

describe('a prescription becomes the steps actually performed', () => {
  test('repeats become one step each, with rest between but not after', () => {
    const all = steps(swim());
    expect(all.map(({ kind }) => kind)).toEqual([
      'work', 'work', 'rest', 'work', 'rest', 'work', 'rest', 'work', 'work',
    ]);
    expect(all.at(-1)?.blockKind).toBe('coolDown');
  });

  test("a block's distance is the total, so each rep gets its share", () => {
    expect(reps(swim()).map(({ distance }) => distance?.value)).toEqual([100, 100, 100, 100]);
    expect(reps(swim()).map(({ repIndex }) => repIndex)).toEqual([1, 2, 3, 4]);
  });

  test('a distance gets a countdown from its target pace', () => {
    expect(reps(swim())[0]).toMatchObject({ duration: 95, targetPace: { seconds: 95 } });
    expect(steps(swim())[0]).toMatchObject({ duration: 380, distance: meters(400) });
  });

  test('a prescribed duration beats one worked out from pace', () => {
    expect(reps(withMainSet({ duration: 400 }))[0].duration).toBe(100);
  });

  test('without a pace or a time there is no clock', () => {
    expect(steps(swim({ targetPace: undefined }))[0].duration).toBeUndefined();
  });

  test('rest is what the send-off leaves after the effort', () => {
    expect(rests(swim()).map(({ duration }) => duration)).toEqual([25, 25, 25]);
  });

  test('an explicit rest wins', () => {
    const session = withMainSet({ restBetweenReps: 45 });
    expect(rests(session).map(({ duration }) => duration)).toEqual([45, 45, 45]);
  });

  test('an impossible send-off falls back to the default rest', () => {
    expect(rests(swim({ sendOff: 60 })).map(({ duration }) => duration)).toEqual([20, 20, 20]);
  });

  test('planned distance is the sum of the efforts', () => {
    expect(plannedDistance(planSession(swim()))).toEqual(meters(1000));
  });
});

describe("pace zones use the athlete's own numbers", () => {
  test("the coach's pace stands unless the athlete opts in", () => {
    expect(effectivePace(swim())?.seconds).toBe(95);
  });

  test('a faster threshold shortens the effort and lengthens the rest', () => {
    const options = { ...DEFAULT_PLAN_OPTIONS, zones: paceZones(80, 300) };
    expect(reps(swim(), options)[0].duration).toBe(80);
    expect(steps(swim(), options).find(({ kind }) => kind === 'rest')?.duration).toBe(40);
  });

  test('easy is slower than threshold, and VO2max is faster', () => {
    expect(zonePace(PLACEHOLDER_ZONES, 'pool', 'threshold')?.seconds).toBe(95);
    expect(zonePace(PLACEHOLDER_ZONES, 'pool', 'recovery')?.seconds).toBeGreaterThan(95);
    expect(zonePace(PLACEHOLDER_ZONES, 'pool', 'vo2max')?.seconds).toBeLessThan(95);
    expect(zonePace(PLACEHOLDER_ZONES, 'run', 'threshold')?.per).toEqual(kilometers(1));
  });

  test('the bike gets no invented pace', () => {
    expect(zonePace(PLACEHOLDER_ZONES, 'bike', 'tempo')).toBeUndefined();
  });
});

describe('a run moves on only when the athlete or the clock says so', () => {
  test('nothing counts before the start', () => {
    const run = createRun(planSession(swim()));
    expect(run.phase).toBe('ready');
    expect(totalElapsed(run, after(60))).toBe(0);
  });

  test('an effort ends when its countdown runs out', () => {
    expect(tick(started(), after(379)).index).toBe(0);
    const run = tick(started(), after(380));
    expect(currentStep(run)?.blockKind).toBe('mainSet');
    expect(run.results).toEqual(['completed']);
  });

  test('with auto-advance off, only the athlete ends an effort', () => {
    expect(tick(started(swim(), MANUAL), after(3600)).index).toBe(0);
  });

  test('a rest ends by itself even when efforts do not', () => {
    const resting = complete(complete(started(swim(), MANUAL), T0), T0);
    expect(isResting(resting)).toBe(true);
    const next = tick(resting, after(25));
    expect(currentStep(next)).toMatchObject({ kind: 'work', repIndex: 2 });
    expect(next.results.at(-1)).toBe('completed');
  });

  test('a phone asleep through several steps catches up at once', () => {
    const timed = withMainSet({ distance: undefined, duration: 180, repeats: 3, restBetweenReps: 30 });
    const session = { ...timed, blocks: [timed.blocks[1]] };
    expect(tick(started(session), after(239)).phase).toBe('running');
    const run = tick(started(session), after(240));
    expect(run.phase).toBe('finished');
    expect(run.results).toEqual(Array(5).fill('completed'));
    expect(totalElapsed(run, after(999))).toBe(240);
  });

  test('a step that ended during sleep leaves the next one part-way through', () => {
    const run = tick(started(), after(390));
    expect(stepElapsed(run, after(390))).toBe(10);
  });

  test('pausing stops the clock, and resuming does not backdate it', () => {
    const paused = pause(started(), after(10));
    expect(totalElapsed(paused, after(600))).toBe(10);
    expect(totalElapsed(resume(paused, after(600)), after(605))).toBe(15);
  });

  test('a paused step does not expire', () => {
    expect(tick(pause(started(), T0), after(600)).index).toBe(0);
  });

  test('stepping back drops the last result and restarts that clock', () => {
    const skipped = skip(started(), after(30));
    expect(skipped.results).toEqual(['skipped']);
    const run = stepBack(skipped, after(40));
    expect(run).toMatchObject({ index: 0, results: [], phase: 'running' });
    expect(stepElapsed(run, after(40))).toBe(0);
    expect(totalElapsed(run, after(40))).toBe(40);
  });
});

describe('the athlete can move the clock', () => {
  test('adding time delays the end of the step', () => {
    const run = adjust(started(), 15);
    expect(currentDuration(run)).toBe(395);
    expect(tick(run, after(380)).index).toBe(0);
    expect(tick(run, after(395)).index).toBe(1);
  });

  test('taking time off brings it forward, and never below zero', () => {
    expect(tick(adjust(started(), -360), after(20)).index).toBe(1);
    expect(currentDuration(adjust(started(), -9999))).toBe(0);
  });

  test('it applies to this step only', () => {
    expect(currentDuration(complete(adjust(started(), 60), T0))).toBe(95);
  });

  test('a step with no clock cannot be adjusted', () => {
    const run = started(swim({ targetPace: undefined }));
    expect(isAdjustable(run)).toBe(false);
    expect(adjust(run, 15)).toBe(run);
  });
});

describe('a run reports what happened without calling any of it a failure', () => {
  test('counts skipped efforts and rests', () => {
    const run = [complete, complete, skip, skip].reduce((state, act) => act(state, T0), started());
    const summary = summarize(run, T0);
    expect(summary).toMatchObject({ workCompleted: 2, workSkipped: 1, restsSkipped: 1 });
    expect(isComplete(summary)).toBe(false);
  });

  test('distance covered counts completed efforts only', () => {
    const run = finish(complete(complete(started(), T0), T0), T0);
    const { distanceCovered, plannedDistance: planned } = summarize(run, T0);
    expect(distanceCovered && inMeters(distanceCovered)).toBe(500);
    expect(planned && inMeters(planned)).toBe(1000);
  });

  test('finishing early leaves the rest unrecorded', () => {
    const run = finish(complete(started(), T0), T0);
    expect(run.phase).toBe('finished');
    expect(run.results).toHaveLength(1);
    expect(summarize(run, T0).workSkipped).toBe(0);
  });

  test('nothing completed is skipped, never missed', () => {
    expect(resultingState(summarize(finish(skip(started(), T0), T0), T0))).toBe('skipped');
  });

  test('completing every step finishes the run', () => {
    const first = started();
    const run = first.plan.steps.reduce((state) => complete(state, T0), first);
    const summary = summarize(run, T0);
    expect(run.phase).toBe('finished');
    expect(isComplete(summary)).toBe(true);
    expect(resultingState(summary)).toBe('completed');
  });
});
