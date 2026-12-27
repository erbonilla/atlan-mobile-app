/** Language is always the athlete's choice. It is never read from the device. */
export type Language = 'en' | 'es';

export const LANGUAGES: readonly Language[] = ['en', 'es'];

/** Each language names itself, in itself. */
export const ENDONYMS: Record<Language, string> = { en: 'English', es: 'Español' };

const LOCALES: Record<Language, string> = { en: 'en-US', es: 'es-ES' };

/** A string that exists in both languages or not at all. */
export type Bilingual = (language: Language) => string;

export function bilingual(en: string, es: string): Bilingual {
  return (language) => (language === 'en' ? en : es);
}

const formatters = new Map<string, Intl.DateTimeFormat>();

export function formatDate(
  date: number,
  language: Language,
  options: Intl.DateTimeFormatOptions
): string {
  const key = language + JSON.stringify(options);
  let formatter = formatters.get(key);
  if (!formatter) {
    formatter = new Intl.DateTimeFormat(LOCALES[language], options);
    formatters.set(key, formatter);
  }
  return formatter.format(date);
}

export const LONG_DAY: Intl.DateTimeFormatOptions = {
  weekday: 'long',
  month: 'short',
  day: 'numeric',
};
