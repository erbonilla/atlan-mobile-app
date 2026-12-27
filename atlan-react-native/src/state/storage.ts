import 'expo-sqlite/localStorage/install';

/** What is stored under `key`, or undefined when nothing is. */
export const readText = (key: string): string | undefined =>
  localStorage.getItem(key) ?? undefined;

/** A full disk must not stop a session in progress, so a failed write is only reported. */
export function writeText(key: string, text: string): void {
  try {
    localStorage.setItem(key, text);
  } catch (error) {
    console.error(`Could not save ${key}`, error);
  }
}
