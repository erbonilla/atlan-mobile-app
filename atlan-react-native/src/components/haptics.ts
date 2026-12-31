import * as Haptics from 'expo-haptics';

const STYLES = {
  heavy: Haptics.ImpactFeedbackStyle.Heavy,
  medium: Haptics.ImpactFeedbackStyle.Medium,
  light: Haptics.ImpactFeedbackStyle.Light,
};

export type Impact = keyof typeof STYLES;

// Not every phone can vibrate, and the app goes on without it.
const ignore = () => undefined;

/** One for each thing that happens, always beside a change on the screen. */
export function vibrate(impact: Impact): void {
  Haptics.impactAsync(STYLES[impact]).catch(ignore);
}

/** The small click of a value moving by one step. */
export function vibrateStep(): void {
  Haptics.selectionAsync().catch(ignore);
}
