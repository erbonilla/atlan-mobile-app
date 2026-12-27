import { paceDuration, sumDistances, type Distance, type Pace } from './measures';
import { zonePace, type PaceZones } from './pace-zones';
import type { BlockKind, Session, SessionBlock } from './training';

export type PlanOptions = {
  /** Left out, the pace the coach attached to the session stands. */
  zones?: PaceZones;
  /** Seconds between repeats when neither the block nor the send-off says. */
  defaultRest: number;
  /** Whether an effort ends by itself when its countdown reaches zero. */
  autoAdvanceWork: boolean;
};

export const DEFAULT_PLAN_OPTIONS: PlanOptions = { defaultRest: 20, autoAdvanceWork: true };

/** One thing the athlete does: an effort, or the rest that follows it. */
export type SessionStep = {
  kind: 'work' | 'rest';
  blockKind: BlockKind;
  detail: string;
  /** Seconds to count down. Left out when nothing in the prescription implies one. */
  duration?: number;
  distance?: Distance;
  targetPace?: Pace;
  /** Position within the block's repeats, from 1. */
  repIndex?: number;
  repTotal?: number;
};

export type SessionPlan = { steps: SessionStep[]; autoAdvancesWork: boolean };

export const workSteps = (plan: SessionPlan): SessionStep[] =>
  plan.steps.filter((step) => step.kind === 'work');

export const plannedDistance = (plan: SessionPlan): Distance | undefined =>
  sumDistances(workSteps(plan).flatMap((step) => step.distance ?? []));

/** The athlete's own zones win when they use them; otherwise the coach's figure stands. */
export const effectivePace = (session: Session, zones?: PaceZones): Pace | undefined =>
  (zones && zonePace(zones, session.discipline, session.intensity)) ?? session.targetPace;

/**
 * Turns the prescription into the steps actually performed. "4 × 100m" becomes
 * four efforts with three rests between them, and none after the last.
 */
export function planSession(
  session: Session,
  options: PlanOptions = DEFAULT_PLAN_OPTIONS
): SessionPlan {
  const pace = effectivePace(session, options.zones);

  const steps = session.blocks.flatMap((block): SessionStep[] => {
    const reps = Math.max(block.repeats ?? 1, 1);
    const distance = block.distance && {
      ...block.distance,
      value: block.distance.value / reps,
    };
    const work = workDuration(block, reps, distance, pace);
    const rest = restBetweenReps(block, work, session.sendOff, options);
    const shared = { blockKind: block.kind, detail: block.detail };

    return Array.from({ length: reps }, (_, index) => index + 1).flatMap((rep) => {
      const effort: SessionStep = {
        ...shared,
        kind: 'work',
        duration: work,
        distance,
        targetPace: distance && pace,
        repIndex: reps > 1 ? rep : undefined,
        repTotal: reps > 1 ? reps : undefined,
      };
      if (rep === reps || rest <= 0) return [effort];
      return [
        effort,
        { ...shared, kind: 'rest', duration: rest, repIndex: rep, repTotal: reps },
      ];
    });
  });

  return { steps, autoAdvancesWork: options.autoAdvanceWork };
}

/** A prescribed duration wins. Failing that, distance and pace imply one. */
function workDuration(
  block: SessionBlock,
  reps: number,
  distance?: Distance,
  pace?: Pace
): number | undefined {
  if (block.duration !== undefined) return block.duration / reps;
  return distance && pace ? paceDuration(pace, distance) : undefined;
}

/**
 * An explicit rest wins. Failing that, it is what the send-off leaves after the
 * effort: 1:35 of work on a 2:00 send-off is a 25-second rest. A send-off too
 * short for the effort falls through to the default.
 */
function restBetweenReps(
  block: SessionBlock,
  work: number | undefined,
  sendOff: number | undefined,
  options: PlanOptions
): number {
  if (block.restBetweenReps !== undefined) return block.restBetweenReps;
  if (sendOff !== undefined && work !== undefined && sendOff > work) return sendOff - work;
  return options.defaultRest;
}
