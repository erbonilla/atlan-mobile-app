import * as Haptics from 'expo-haptics';
import { useEffect, useEffectEvent, useRef, useState } from 'react';

import { planSession, type PlanOptions } from '@/core/session-plan';
import {
  createRun,
  isResting,
  summarize,
  tick,
  type SessionRun,
  type SessionRunSummary,
} from '@/core/session-run';
import type { Session } from '@/core/training';

/** Four redraws a second: a countdown never looks stuck, and the battery lasts. */
const TICK_MS = 250;

type Impact = 'heavy' | 'medium';

/** Felt through a waterproof pouch, where a sound or a flash would be missed. */
function vibrate(impact: Impact): void {
  const style = Haptics.ImpactFeedbackStyle[impact === 'heavy' ? 'Heavy' : 'Medium'];
  // Not every phone can vibrate, and the session goes on without it.
  Haptics.impactAsync(style).catch(() => undefined);
}

/**
 * Keeps a run and the clock that drives it. `onFinish` is called as the run
 * ends, before the summary is closed, so a finished session is saved even if
 * the app is closed on that screen.
 */
export function useSessionRun(
  session: Session,
  options: PlanOptions,
  onFinish: (summary: SessionRunSummary) => void
) {
  const [run, setRun] = useState(() => createRun(planSession(session, options)));
  const [now, setNow] = useState(Date.now);
  // Two touches can land before a redraw, and the second must build on the first.
  const latest = useRef(run);

  const apply = (change: (run: SessionRun, now: number) => SessionRun, impact?: Impact) => {
    const time = Date.now();
    const previous = latest.current;
    const next = change(previous, time);
    latest.current = next;
    setRun(next);
    setNow(time);
    if (impact) vibrate(impact);
    if (next.phase === 'finished' && previous.phase !== 'finished') {
      onFinish(summarize(next, time));
    }
  };

  const onTick = useEffectEvent(() => {
    const before = latest.current;
    const retiresStep = tick(before, Date.now()).index !== before.index;
    apply(tick, retiresStep ? (isResting(before) ? 'medium' : 'heavy') : undefined);
  });

  const isRunning = run.phase === 'running';
  useEffect(() => {
    if (!isRunning) return;
    const timer = setInterval(onTick, TICK_MS);
    return () => clearInterval(timer);
  }, [isRunning]);

  return { run, now, apply };
}
