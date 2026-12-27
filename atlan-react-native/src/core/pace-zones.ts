import { kilometers, meters, type Pace } from './measures';
import type { Discipline, Intensity } from './training';

/** The athlete's own threshold paces. */
export type PaceZones = { swimThreshold: Pace; runThreshold: Pace };

export const paceZones = (swimSeconds: number, runSeconds: number): PaceZones => ({
  swimThreshold: { seconds: swimSeconds, per: meters(100) },
  runThreshold: { seconds: runSeconds, per: kilometers(1) },
});

/**
 * Multipliers on threshold pace; above 1 is slower. A simple estimate that no
 * coach has validated, which is why zones are opt-in.
 */
const PACE_MULTIPLIER: Record<Intensity, number> = {
  recovery: 1.25,
  aerobic: 1.15,
  tempo: 1.06,
  threshold: 1,
  vo2max: 0.94,
  technique: 1.2,
};

/** Undefined where pace is the wrong unit: the bike is governed by power. */
export function zonePace(
  zones: PaceZones,
  discipline: Discipline,
  intensity: Intensity
): Pace | undefined {
  let base: Pace;
  if (discipline === 'pool' || discipline === 'openWater') base = zones.swimThreshold;
  else if (discipline === 'run') base = zones.runThreshold;
  else return undefined;
  return { ...base, seconds: Math.round(base.seconds * PACE_MULTIPLIER[intensity]) };
}
