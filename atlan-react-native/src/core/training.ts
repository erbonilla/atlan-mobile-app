import { addDays, isSameDay, startOfDay } from './days';
import type { Distance, Pace } from './measures';

export type Discipline = 'pool' | 'openWater' | 'run' | 'bike' | 'strength' | 'rest';

export type Intensity = 'recovery' | 'aerobic' | 'tempo' | 'threshold' | 'vo2max' | 'technique';

/**
 * There is no `missed` state. The plan absorbs disruption, it does not mark it,
 * and a skipped session is a legitimate outcome.
 */
export type SessionState = 'planned' | 'inProgress' | 'completed' | 'swapped' | 'skipped';

export type BlockKind = 'warmUp' | 'mainSet' | 'coolDown' | 'drill';

export type SessionBlock = {
  id: string;
  kind: BlockKind;
  detail: string;
  /** The total across every repeat: "4 × 100m" is 400 m with `repeats: 4`. */
  distance?: Distance;
  /** Seconds, also the total across every repeat. */
  duration?: number;
  repeats?: number;
  /** Seconds. Left out, the rest is worked out from the send-off. */
  restBetweenReps?: number;
};

/** Weekday numbers match `Date.getDay()`. */
export type ClassSlot = { weekday: number; hour: number; minute: number };

/** The measured part of a finished session, as opposed to what was planned. */
export type SessionOutcome = {
  /** Left out when the workout gave no way to tell how far the athlete got. */
  distance?: Distance;
  /** Seconds. */
  elapsed: number;
};

export type Session = {
  id: string;
  date: number;
  discipline: Discipline;
  title: string;
  distance?: Distance;
  /** Seconds. */
  estimatedDuration: number;
  intensity: Intensity;
  blocks: SessionBlock[];
  targetPace?: Pace;
  /** Seconds. */
  sendOff?: number;
  state: SessionState;
  /** Key into the "Why" content. */
  rationaleKey?: string;
  /** Set when this is a class on the club's timetable. */
  clubClass?: ClassSlot;
  /** Left out when nothing measured the session, as with a club class. */
  outcome?: SessionOutcome;
};

export type TrainingWeek = {
  id: string;
  startDate: number;
  sessions: Session[];
  blockIndex: number;
  /** 0 when the week does not belong to a numbered training block. */
  blockTotal: number;
};

export const newId = (): string =>
  `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 12)}`;

type NewSession = Omit<Session, 'id' | 'blocks' | 'state'> & {
  blocks?: Omit<SessionBlock, 'id'>[];
  state?: SessionState;
};

export function createSession({ blocks = [], state = 'planned', ...rest }: NewSession): Session {
  return {
    ...rest,
    id: newId(),
    state,
    blocks: blocks.map((block) => ({ ...block, id: newId() })),
  };
}

/** Rest is not started, and a session that has ended is not started again. */
export const isStartable = ({ discipline, state }: Session): boolean =>
  discipline !== 'rest' && (state === 'planned' || state === 'inProgress');

/**
 * Whether the athlete gave this session its result. The example week comes with
 * sessions already marked as completed or skipped; those are not theirs.
 */
export function isRecorded(session: Session): boolean {
  if (session.discipline === 'rest') return false;
  switch (session.state) {
    case 'planned':
    case 'inProgress':
      return false;
    case 'swapped':
      return true;
    case 'completed':
    case 'skipped':
      return session.outcome !== undefined || session.clubClass !== undefined;
  }
}

/** The planned figure stands in only when the session was completed unmeasured. */
export function completedDistance(session: Session): Distance | undefined {
  if (session.state !== 'completed') return undefined;
  return session.outcome ? session.outcome.distance : session.distance;
}

/** Measured time only, so a class adds none. */
export function completedDuration(session: Session): number {
  if (session.state !== 'completed') return 0;
  return session.outcome?.elapsed ?? 0;
}

export const hasBlock = (week: TrainingWeek): boolean => week.blockTotal > 0;

/** Whether `date` falls in the seven days that begin on the week's start date. */
export function coversDate(week: TrainingWeek, date: number): boolean {
  const start = startOfDay(week.startDate);
  return date >= start && date < addDays(start, 7);
}

/** A session that can still be started wins over one already behind the athlete. */
export function sessionOn(week: TrainingWeek, date: number): Session | undefined {
  const sameDay = week.sessions.filter((session) => isSameDay(session.date, date));
  return sameDay.find(isStartable) ?? sameDay[0];
}

/** The next session on a later day that can still be started. */
export function nextSessionAfter(week: TrainingWeek, date: number): Session | undefined {
  return week.sessions
    .filter(
      (session) => isStartable(session) && session.date > date && !isSameDay(session.date, date)
    )
    .sort((a, b) => a.date - b.date)[0];
}
