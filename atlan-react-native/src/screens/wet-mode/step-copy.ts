import { BLOCK_NAMES, INTENSITY_NAMES } from '@/core/copy';
import { bilingual, type Language } from '@/core/localization';
import { formatClock, formatDistance, formatNumber, formatPace } from '@/core/measures';
import type { SessionStep } from '@/core/session-plan';
import { currentStep, remaining, type SessionRun } from '@/core/session-run';
import type { Intensity } from '@/core/training';

const COPY = {
  rest: bilingual('Rest', 'Descanso'),
  complete: bilingual('Session complete', 'Sesión completa'),
  target: bilingual('target', 'objetivo'),
  of: bilingual('of', 'de'),
};

/** Where the athlete is: "Main set · 2 of 4 · Threshold". */
export function stepName(run: SessionRun, intensity: Intensity, language: Language): string {
  const step = currentStep(run);
  if (!step) return COPY.complete(language);
  if (step.kind === 'rest') return COPY.rest(language);
  return [
    BLOCK_NAMES[step.blockKind](language),
    step.repIndex && `${step.repIndex} ${COPY.of(language)} ${step.repTotal}`,
    INTENSITY_NAMES[intensity](language),
  ]
    .filter(Boolean)
    .join(' · ');
}

/** What the clock is counting: "100 m · target 1:35". */
export function stepEffort(step: SessionStep, language: Language): string {
  const parts = [
    step.distance && formatDistance(step.distance),
    step.targetPace && `${COPY.target(language)} ${formatPace(step.targetPace)}`,
  ].filter(Boolean);
  if (parts.length > 0) return parts.join(' · ');
  return step.duration === undefined ? step.detail : formatClock(step.duration);
}

/**
 * The countdown. A step with nothing to count down from shows its distance,
 * because a stopwatch counting up is not a target.
 */
export function headline(run: SessionRun, now: number): { value: string; unit?: string } {
  const left = remaining(run, now);
  if (left !== undefined) return { value: formatClock(left) };
  const distance = currentStep(run)?.distance;
  return distance ? { value: formatNumber(distance.value), unit: distance.unit } : { value: '—' };
}
