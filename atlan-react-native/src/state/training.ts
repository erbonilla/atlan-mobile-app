/** The one training log that every screen reads. */
import { clubWeek, type ClubChoice } from '@/core/club';
import type { SessionRunSummary } from '@/core/session-run';
import { applySwap, type SwapOutcome, type SwapProposal } from '@/core/session-swap';
import type { Session, SessionState } from '@/core/training';
import {
  chooseClasses,
  createLog,
  parseLog,
  recordRun,
  setSessionState,
  startNewWeekIfNeeded,
  type TrainingLog,
} from '@/core/training-log';
import { createStore, useStore } from './create-store';
import { sampleWeek } from './sample-week';
import { readText, writeText } from './storage';

const STORAGE_KEY = 'atlan.training-log';

/** Training that cannot be read is copied aside, never overwritten. */
function load(): TrainingLog {
  const text = readText(STORAGE_KEY);
  if (text !== undefined) {
    try {
      return parseLog(text);
    } catch (error) {
      console.error('Saved training could not be read', error);
      writeText(`${STORAGE_KEY}.unreadable-${Date.now()}`, text);
    }
  }
  return createLog(sampleWeek(Date.now()));
}

const store = createStore(load());

export const getTrainingLog = store.get;

export const useTrainingLog = (): TrainingLog => useStore(store);

export const useSession = (id: string): Session | undefined =>
  useTrainingLog().currentWeek.sessions.find((session) => session.id === id);

function save(log: TrainingLog): void {
  store.set(log);
  writeText(STORAGE_KEY, JSON.stringify(log));
}

/** Call whenever the app comes forward: it may have been days. */
export function refreshWeek(): void {
  const log = store.get();
  const now = Date.now();
  const { clubChoice } = log;
  const makeWeek = () => (clubChoice ? clubWeek(clubChoice, now) : sampleWeek(now));
  save(startNewWeekIfNeeded(log, now, makeWeek));
}

export const recordState = (id: string, state: SessionState): void =>
  save(setSessionState(store.get(), id, state));

export const recordSummary = (id: string, summary: SessionRunSummary): void =>
  save(recordRun(store.get(), id, summary));

export const chooseClub = (choice: ClubChoice): void =>
  save(chooseClasses(store.get(), choice, Date.now()));

/** The week rebalances quietly. No catch-up session is added after a skip. */
export function resolveSwap(proposal: SwapProposal, outcome: SwapOutcome): void {
  const log = store.get();
  save({ ...log, currentWeek: applySwap(log.currentWeek, proposal, outcome) });
}
