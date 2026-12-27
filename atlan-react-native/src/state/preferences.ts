import { LANGUAGES, type Language } from '@/core/localization';
import { paceZones, type PaceZones } from '@/core/pace-zones';
import type { PlanOptions } from '@/core/session-plan';
import { createStore, useStore } from './create-store';
import { readText, writeText } from './storage';

export type Preferences = {
  /** Set by the last step of onboarding. Until then, onboarding is the app. */
  onboarded: boolean;
  language: Language;
  notifyReminders: boolean;
  notifySwaps: boolean;
  shareTrainingData: boolean;
  /** Off by default: working out targets from a threshold is a claim about the body. */
  useZones: boolean;
  /** Seconds per 100 m. */
  swimThreshold: number;
  /** Seconds per kilometre. */
  runThreshold: number;
  /** Seconds. */
  defaultRest: number;
  autoAdvanceWork: boolean;
};

const DEFAULTS: Preferences = {
  onboarded: false,
  language: 'en',
  notifyReminders: true,
  notifySwaps: true,
  shareTrainingData: false,
  useZones: false,
  swimThreshold: 95,
  runThreshold: 300,
  defaultRest: 20,
  autoAdvanceWork: true,
};

const STORAGE_KEY = 'atlan.preferences';

/** Keeps each saved value that still has the right type, and the default for the rest. */
export function parsePreferences(text: string | undefined): Preferences {
  let saved: Partial<Record<string, unknown>> = {};
  try {
    saved = JSON.parse(text ?? '{}') ?? {};
  } catch (error) {
    console.error('Saved preferences could not be read', error);
  }
  const known = Object.entries(DEFAULTS).filter(([key, value]) => typeof saved[key] === typeof value);
  const merged = {
    ...DEFAULTS,
    ...Object.fromEntries(known.map(([key]) => [key, saved[key]])),
  } as Preferences;
  return LANGUAGES.includes(merged.language) ? merged : { ...merged, language: DEFAULTS.language };
}

const store = createStore(parsePreferences(readText(STORAGE_KEY)));

export const getPreferences = store.get;

export const usePreferences = (): Preferences => useStore(store);

export const useLanguage = (): Language => usePreferences().language;

export function setPreferences(change: Partial<Preferences>): void {
  store.set({ ...store.get(), ...change });
  writeText(STORAGE_KEY, JSON.stringify(store.get()));
}

/** Undefined unless the athlete opted in, and then the coach's pace stands. */
export const zonesFrom = (preferences: Preferences): PaceZones | undefined =>
  preferences.useZones
    ? paceZones(preferences.swimThreshold, preferences.runThreshold)
    : undefined;

export const planOptionsFrom = (preferences: Preferences): PlanOptions => ({
  zones: zonesFrom(preferences),
  defaultRest: preferences.defaultRest,
  autoAdvanceWork: preferences.autoAdvanceWork,
});
