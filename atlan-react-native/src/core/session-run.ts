/**
 * The state machine behind a session in progress. Pure functions with no timers:
 * the screen supplies `now` and these decide what it means.
 *
 * Time comes from the wall clock, never from counted ticks. The phone may sleep
 * in its pouch, and a rest has to end on time anyway.
 */
import { sumDistances, type Distance } from './measures';
import { plannedDistance, workSteps, type SessionPlan, type SessionStep } from './session-plan';
import type { SessionState } from './training';

export type StepResult = 'completed' | 'skipped';

export type SessionRun = {
  readonly plan: SessionPlan;
  readonly phase: 'ready' | 'running' | 'paused' | 'finished';
  /** Position in `plan.steps`. Equals its length once every step is behind. */
  readonly index: number;
  /** One entry for each step already left behind. */
  readonly results: readonly StepResult[];
  /** What the athlete added to or took off each countdown today, in seconds. */
  readonly durationOverrides: Readonly<Record<number, number>>;
  /** Epoch milliseconds. Undefined whenever nothing is counting. */
  readonly resumedAt?: number;
  /** Seconds. */
  readonly stepAccumulated: number;
  readonly totalAccumulated: number;
};

export const createRun = (plan: SessionPlan): SessionRun => ({
  plan,
  phase: 'ready',
  index: 0,
  results: [],
  durationOverrides: {},
  stepAccumulated: 0,
  totalAccumulated: 0,
});

// Position

export const currentStep = (run: SessionRun): SessionStep | undefined => run.plan.steps[run.index];

export const nextStep = (run: SessionRun): SessionStep | undefined =>
  run.plan.steps[run.index + 1];

export const isResting = (run: SessionRun): boolean => currentStep(run)?.kind === 'rest';

// Clock

const runningSeconds = (run: SessionRun, now: number): number =>
  run.phase === 'running' && run.resumedAt !== undefined
    ? Math.max(now - run.resumedAt, 0) / 1000
    : 0;

export const stepElapsed = (run: SessionRun, now: number): number =>
  run.stepAccumulated + runningSeconds(run, now);

export const totalElapsed = (run: SessionRun, now: number): number =>
  run.totalAccumulated + runningSeconds(run, now);

/** The current countdown, with today's adjustment. */
export const currentDuration = (run: SessionRun): number | undefined =>
  run.durationOverrides[run.index] ?? currentStep(run)?.duration;

export function remaining(run: SessionRun, now: number): number | undefined {
  const target = currentDuration(run);
  return target === undefined ? undefined : Math.max(target - stepElapsed(run, now), 0);
}

export const isAdjustable = (run: SessionRun): boolean =>
  run.phase !== 'finished' && currentDuration(run) !== undefined;

/** Moves this step's countdown only, and never below zero. */
export function adjust(run: SessionRun, seconds: number): SessionRun {
  const current = currentDuration(run);
  if (current === undefined || run.phase === 'finished') return run;
  return {
    ...run,
    durationOverrides: { ...run.durationOverrides, [run.index]: Math.max(current + seconds, 0) },
  };
}

/** Moves elapsed time out of the live clock and into the totals. */
function fold(run: SessionRun, now: number): SessionRun {
  const elapsed = runningSeconds(run, now);
  return {
    ...run,
    stepAccumulated: run.stepAccumulated + elapsed,
    totalAccumulated: run.totalAccumulated + elapsed,
    resumedAt: undefined,
  };
}

// Transport

export function start(run: SessionRun, now: number): SessionRun {
  if (run.phase !== 'ready') return run;
  if (run.plan.steps.length === 0) return { ...run, phase: 'finished' };
  return { ...run, phase: 'running', resumedAt: now };
}

export const pause = (run: SessionRun, now: number): SessionRun =>
  run.phase === 'running' ? { ...fold(run, now), phase: 'paused' } : run;

export const resume = (run: SessionRun, now: number): SessionRun =>
  run.phase === 'paused' ? { ...run, phase: 'running', resumedAt: now } : run;

export const togglePause = (run: SessionRun, now: number): SessionRun =>
  run.phase === 'paused' ? resume(run, now) : pause(run, now);

function advance(run: SessionRun, result: StepResult, now: number): SessionRun {
  if (run.phase !== 'running' && run.phase !== 'paused') return run;
  const index = run.index + 1;
  const next = {
    ...fold(run, now),
    index,
    results: [...run.results, result],
    stepAccumulated: 0,
  };
  if (index >= run.plan.steps.length) return { ...next, phase: 'finished' };
  return run.phase === 'running' ? { ...next, resumedAt: now } : next;
}

export const complete = (run: SessionRun, now: number): SessionRun =>
  advance(run, 'completed', now);

export const skip = (run: SessionRun, now: number): SessionRun => advance(run, 'skipped', now);

/** Goes back one step and drops its result. Mistaken swipes happen with wet hands. */
export function stepBack(run: SessionRun, now: number): SessionRun {
  if (run.index === 0) return run;
  return {
    ...fold(run, now),
    phase: run.phase === 'finished' ? 'paused' : run.phase,
    index: run.index - 1,
    results: run.results.slice(0, -1),
    stepAccumulated: 0,
    resumedAt: run.phase === 'running' ? now : undefined,
  };
}

/** Ends the session where it stands. Steps not reached stay unrecorded. */
export const finish = (run: SessionRun, now: number): SessionRun =>
  run.phase === 'finished' ? run : { ...fold(run, now), phase: 'finished' };

/**
 * Ends every step whose time ran out. A rest always ends by itself; an effort
 * does unless the athlete turned that off. After a long sleep several steps may
 * end at once, each at the moment its own countdown reached zero.
 */
export function tick(run: SessionRun, now: number): SessionRun {
  let next = run;
  while (next.phase === 'running') {
    const target = currentDuration(next);
    if (target === undefined || !(isResting(next) || next.plan.autoAdvancesWork)) break;
    const overshoot = stepElapsed(next, now) - target;
    if (overshoot < 0) break;
    next = complete(next, now - overshoot * 1000);
  }
  return next;
}

// Summary

/** What happened, stated without judgement: no percentage and no streak. */
export type SessionRunSummary = {
  elapsed: number;
  distanceCovered?: Distance;
  plannedDistance?: Distance;
  workCompleted: number;
  workSkipped: number;
  workPlanned: number;
  restsSkipped: number;
};

export function summarize(run: SessionRun, now: number): SessionRunSummary {
  const reached = run.plan.steps
    .slice(0, run.results.length)
    .map((step, index) => ({ step, result: run.results[index] }));
  const count = (kind: SessionStep['kind'], result: StepResult) =>
    reached.filter((entry) => entry.step.kind === kind && entry.result === result).length;

  return {
    elapsed: totalElapsed(run, now),
    distanceCovered: sumDistances(
      reached.flatMap(({ step, result }) =>
        step.kind === 'work' && result === 'completed' ? (step.distance ?? []) : []
      )
    ),
    plannedDistance: plannedDistance(run.plan),
    workCompleted: count('work', 'completed'),
    workSkipped: count('work', 'skipped'),
    workPlanned: workSteps(run.plan).length,
    restsSkipped: count('rest', 'skipped'),
  };
}

export const isComplete = (summary: SessionRunSummary): boolean =>
  summary.workCompleted === summary.workPlanned;

export const resultingState = (summary: SessionRunSummary): SessionState =>
  summary.workCompleted === 0 ? 'skipped' : 'completed';
