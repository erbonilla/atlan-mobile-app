/** Words for the training model, shared by every screen that shows a session. */
import { slotTime, CLUB_PLANS, type ClubPlan } from './club';
import { bilingual, type Bilingual, type Language } from './localization';
import type { BlockKind, Discipline, Intensity, Session, SessionState } from './training';

export const DISCIPLINE_NAMES: Record<Discipline, Bilingual> = {
  pool: bilingual('Pool', 'Piscina'),
  openWater: bilingual('Open water', 'Aguas abiertas'),
  run: bilingual('Run', 'Carrera'),
  bike: bilingual('Bike', 'Ciclismo'),
  strength: bilingual('Strength', 'Fuerza'),
  rest: bilingual('Rest', 'Descanso'),
};

export const INTENSITY_NAMES: Record<Intensity, Bilingual> = {
  recovery: bilingual('Recovery', 'Recuperación'),
  aerobic: bilingual('Aerobic', 'Aeróbico'),
  tempo: bilingual('Tempo', 'Tempo'),
  threshold: bilingual('Threshold', 'Umbral'),
  vo2max: bilingual('VO2max', 'VO2max'),
  technique: bilingual('Technique', 'Técnica'),
};

export const BLOCK_NAMES: Record<BlockKind, Bilingual> = {
  warmUp: bilingual('Warm-up', 'Calentamiento'),
  mainSet: bilingual('Main set', 'Serie principal'),
  coolDown: bilingual('Cool-down', 'Vuelta a la calma'),
  drill: bilingual('Drill', 'Técnica'),
};

/** Planned sessions need no label: "Planned" on every future row is noise. */
export const STATE_LABELS: Partial<Record<SessionState, Bilingual>> = {
  inProgress: bilingual('In progress', 'En curso'),
  completed: bilingual('Completed', 'Completada'),
  swapped: bilingual('Swapped', 'Cambiada'),
  skipped: bilingual('Skipped', 'Omitida'),
};

/** By weekday number, from Monday as 1. */
export const WEEKDAY_NAMES: Record<number, Bilingual> = {
  1: bilingual('Monday', 'Lunes'),
  2: bilingual('Tuesday', 'Martes'),
  3: bilingual('Wednesday', 'Miércoles'),
  4: bilingual('Thursday', 'Jueves'),
  5: bilingual('Friday', 'Viernes'),
  6: bilingual('Saturday', 'Sábado'),
};

const SWIM_CLASS = bilingual('Swim class', 'Clase de natación');

/** A coach writes workout titles, so those stay as written. */
export const sessionTitle = ({ title, clubClass }: Session, language: Language): string =>
  clubClass ? `${SWIM_CLASS(language)} · ${slotTime(clubClass)}` : title;

export function planFrequency(plan: ClubPlan, language: Language): string {
  const { classesPerWeek: count } = CLUB_PLANS[plan];
  return language === 'en'
    ? `${count} ${count === 1 ? 'session' : 'sessions'} a week`
    : `${count} ${count === 1 ? 'sesión' : 'sesiones'} por semana`;
}
