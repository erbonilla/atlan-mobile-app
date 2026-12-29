/**
 * The club as it runs: its swim plans, its weekly timetable, and the week those
 * give an athlete. The facts come from the club's PRODUCT document.
 */
import { createSession, newId, type ClassSlot, type Session, type TrainingWeek } from './training';

/** The names stay in Spanish in both languages. */
export const CLUB_PLANS = {
  delfin: { name: 'Delfín', classesPerWeek: 1 },
  tiburon: { name: 'Tiburón', classesPerWeek: 2 },
  orca: { name: 'Orca', classesPerWeek: 3 },
} as const;

export type ClubPlan = keyof typeof CLUB_PLANS;

export const CLUB_PLAN_IDS = Object.keys(CLUB_PLANS) as ClubPlan[];

export const TUESDAY = 2;

const slot = (weekday: number, hour: number, minute = 0): ClassSlot => ({ weekday, hour, minute });

/**
 * Any plan can use any class, from age 12 on weekdays and 8 on Saturday. The coach places
 * people by level.
 */
export const TIMETABLE: readonly ClassSlot[] = [
  slot(1, 16), slot(1, 17), slot(1, 18),
  slot(TUESDAY, 19),
  slot(3, 16), slot(3, 17), slot(3, 18),
  slot(4, 19),
  slot(5, 16), slot(5, 17),
  slot(6, 8, 30), slot(6, 9, 30),
];

export const CLUB_WEEKDAYS = [1, TUESDAY, 3, 4, 5, 6] as const;

export const slotId = ({ weekday, hour, minute }: ClassSlot): string =>
  `${weekday}-${hour}-${minute}`;

/** "5:00 p.m.", which the club writes the same way in both languages. */
export const slotTime = ({ hour, minute }: ClassSlot): string =>
  `${((hour + 11) % 12) + 1}:${String(minute).padStart(2, '0')} ${hour < 12 ? 'a.m.' : 'p.m.'}`;

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;

/** The club is in Costa Rica, UTC-6 all year, whatever the phone's time zone says. */
const CLUB_OFFSET = 6 * HOUR;

/** Epoch milliseconds for a date and time at the club. Months count from 1. */
export const clubTime = (
  year: number, month: number, day: number, hour = 0, minute = 0
): number => Date.UTC(year, month - 1, day, hour, minute) + CLUB_OFFSET;

/** The Tuesday class starts in January 2027. */
export const TUESDAY_START = clubTime(2027, 1, 1);

/** Only for telling when a class is over. Not for display. */
const CLASS_SECONDS = 60 * 60;

/** A note the athlete makes to themselves, not a booking. */
export type ClubChoice = {
  plan: ClubPlan;
  /** In timetable order. */
  slots: ClassSlot[];
};

/** Undefined unless there is exactly one real class for each weekly session. */
export function createClubChoice(plan: ClubPlan, slots: ClassSlot[]): ClubChoice | undefined {
  const wanted = new Set(slots.map(slotId));
  const ordered = TIMETABLE.filter((candidate) => wanted.has(slotId(candidate)));
  if (ordered.length !== wanted.size || ordered.length !== CLUB_PLANS[plan].classesPerWeek) {
    return undefined;
  }
  return { plan, slots: ordered };
}

export const createClubSession = (clubClass: ClassSlot, date: number): Session =>
  createSession({
    date,
    discipline: 'pool',
    title: 'Swim class',
    estimatedDuration: CLASS_SECONDS,
    intensity: 'technique',
    clubClass,
  });

/** The seven days from `date`, holding the chosen classes that have not ended. */
export function clubWeek({ slots }: ClubChoice, date: number): TrainingWeek {
  // Shifted so that UTC days line up with days at the club.
  const today = Math.floor((date - CLUB_OFFSET) / DAY) * DAY;
  const sessions = Array.from({ length: 7 }, (_, offset) => today + offset * DAY).flatMap((day) =>
    slots
      .filter(({ weekday }) => weekday === new Date(day).getUTCDay())
      .map((clubClass) => {
        const begins = day + CLUB_OFFSET + clubClass.hour * HOUR + clubClass.minute * 60 * 1000;
        return createClubSession(clubClass, begins);
      })
      .filter(
        ({ date: begins, clubClass }) =>
          begins + CLASS_SECONDS * 1000 > date &&
          (clubClass?.weekday !== TUESDAY || begins >= TUESDAY_START)
      )
  );

  return { id: newId(), startDate: today + CLUB_OFFSET, sessions, blockIndex: 0, blockTotal: 0 };
}

export const CLUB_PHONE_LABEL = '8373-1111';
export const CLUB_DIRECTIONS_URL = 'https://maps.app.goo.gl/tfSCj2ifG9LqATgbA';

/** Opens a chat with the club. "(APP)" shows where the message came from. */
export const whatsAppUrl = (message: string): string =>
  `https://wa.me/50683731111?text=${encodeURIComponent(`${message} (APP)`)}`;
