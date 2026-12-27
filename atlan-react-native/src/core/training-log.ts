/** What the athlete has done, kept on the phone as one JSON document. */
import { clubWeek, type ClubChoice } from './club';
import { resultingState, isComplete, type SessionRunSummary } from './session-run';
import {
  coversDate,
  isRecorded,
  type Session,
  type SessionState,
  type TrainingWeek,
} from './training';

const CURRENT_VERSION = 1;

export type TrainingLog = {
  version: number;
  currentWeek: TrainingWeek;
  /** Weeks that have ended, oldest first. */
  pastWeeks: TrainingWeek[];
  /** Left out until the athlete chooses their plan and class times. */
  clubChoice?: ClubChoice;
};

export const createLog = (currentWeek: TrainingWeek): TrainingLog => ({
  version: CURRENT_VERSION,
  currentWeek,
  pastWeeks: [],
});

function updateSession(
  log: TrainingLog,
  id: string,
  update: (session: Session) => Session
): TrainingLog {
  const sessions = log.currentWeek.sessions.map((session) =>
    session.id === id ? update(session) : session
  );
  return { ...log, currentWeek: { ...log.currentWeek, sessions } };
}

export const setSessionState = (log: TrainingLog, id: string, state: SessionState): TrainingLog =>
  updateSession(log, id, (session) => ({ ...session, state }));

/** Records a finished run: how it ended, and how much of it was done. */
export const recordRun = (log: TrainingLog, id: string, summary: SessionRunSummary): TrainingLog =>
  updateSession(log, id, (session) => ({
    ...session,
    state: resultingState(summary),
    outcome: { distance: distanceDone(session, summary), elapsed: summary.elapsed },
  }));

function distanceDone(session: Session, summary: SessionRunSummary) {
  if (summary.plannedDistance) {
    return summary.distanceCovered ?? { value: 0, unit: summary.plannedDistance.unit };
  }
  // Timed work has no distance for each effort, so a run that stopped early
  // cannot say how far it went.
  return isComplete(summary) ? session.distance : undefined;
}

/** Ended weeks, newest first, holding only what the athlete recorded. */
export const recordedPastWeeks = (log: TrainingLog): TrainingWeek[] =>
  log.pastWeeks
    .map((week) => ({
      ...week,
      sessions: week.sessions.filter(isRecorded).sort((a, b) => b.date - a.date),
    }))
    .filter((week) => week.sessions.length > 0)
    .reverse();

/** Starts a week of the chosen classes. Changing later keeps every recorded class. */
export function chooseClasses(log: TrainingLog, choice: ClubChoice, date: number): TrainingLog {
  const week = clubWeek(choice, date);
  if (!log.clubChoice) {
    return {
      ...log,
      clubChoice: choice,
      pastWeeks: [...log.pastWeeks, log.currentWeek],
      currentWeek: week,
    };
  }
  const recorded = log.currentWeek.sessions.filter(({ state }) => state !== 'planned');
  const added = week.sessions.filter(
    (session) => !recorded.some((done) => done.date === session.date)
  );
  return {
    ...log,
    clubChoice: choice,
    currentWeek: { ...week, sessions: [...recorded, ...added].sort((a, b) => a.date - b.date) },
  };
}

/** Moves the current week into the past once it has ended. Otherwise returns `log` itself. */
export function startNewWeekIfNeeded(
  log: TrainingLog,
  date: number,
  makeWeek: () => TrainingWeek
): TrainingLog {
  if (coversDate(log.currentWeek, date)) return log;
  return { ...log, pastWeeks: [...log.pastWeeks, log.currentWeek], currentWeek: makeWeek() };
}

/** Throws when the text is damaged or was written by a later version of the app. */
export function parseLog(text: string): TrainingLog {
  const log = JSON.parse(text) as TrainingLog;
  if (!Array.isArray(log?.currentWeek?.sessions) || !Array.isArray(log.pastWeeks)) {
    throw new Error('The saved training is not in a format this app can read.');
  }
  if (!(log.version <= CURRENT_VERSION)) {
    throw new Error(`The saved training has unsupported version ${log.version}.`);
  }
  return log;
}
