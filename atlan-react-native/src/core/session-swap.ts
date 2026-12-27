/**
 * Offers a lighter alternative for a session that no longer fits.
 *
 * This is a placeholder. Real periodization has to keep the week's balance of
 * intensity, and a coach must review it before athletes rely on it.
 */
import { addDays } from './days';
import { createSession, type Session, type TrainingWeek } from './training';

export type SwapReason =
  | 'timeConstrained'
  | 'facilityUnavailable'
  | 'fatigueSignal'
  | 'scheduleCollision';

export type SwapProposal = { original: Session; alternative: Session; reason: SwapReason };

/** Both outcomes are legitimate. Neither is a failure. */
export type SwapOutcome = 'accepted' | 'skipped';

export function proposeSwap(session: Session, reason: SwapReason): SwapProposal | undefined {
  if (session.state !== 'planned') return undefined;

  const estimatedDuration = session.estimatedDuration / 2;
  return {
    original: session,
    reason,
    alternative: createSession({
      date: addDays(session.date, 1),
      discipline: session.discipline,
      title: `Easy aerobic · ~${Math.floor(estimatedDuration / 60)} min`,
      distance: session.distance && {
        ...session.distance,
        value: Math.round(session.distance.value / 2),
      },
      estimatedDuration,
      intensity: 'aerobic',
      rationaleKey: 'why.swap.lowerCost',
    }),
  };
}

export function applySwap(
  week: TrainingWeek,
  { original, alternative }: SwapProposal,
  outcome: SwapOutcome
): TrainingWeek {
  if (!week.sessions.some((session) => session.id === original.id)) return week;

  const state = outcome === 'accepted' ? 'swapped' : 'skipped';
  const sessions = week.sessions.map((session) =>
    session.id === original.id ? { ...session, state } : session
  ) satisfies Session[];
  if (outcome === 'accepted') sessions.push(alternative);
  return { ...week, sessions: sessions.sort((a, b) => a.date - b.date) };
}
