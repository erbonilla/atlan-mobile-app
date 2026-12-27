import * as Brightness from 'expo-brightness';
import { useEffect } from 'react';
import { AppState, Platform } from 'react-native';

/** Full brightness against sun glare, for as long as this screen is in front. */
export function useFullBrightness(): void {
  useEffect(() => {
    // The athlete's own level, held while it is overridden.
    let saved: Promise<number> | undefined;

    const raise = async () => {
      if (saved || !(await Brightness.isAvailableAsync())) return;
      saved = Brightness.getBrightnessAsync();
      await saved;
      await Brightness.setBrightnessAsync(1);
    };

    const restore = async () => {
      if (!saved) return;
      const level = await saved;
      saved = undefined;
      if (Platform.OS === 'android') {
        // Android overrides the level for this app only, and can simply let go.
        await Brightness.restoreSystemBrightnessAsync();
      } else if ((await Brightness.getBrightnessAsync()) > 0.99) {
        // Left alone if the athlete turned it down during the session.
        await Brightness.setBrightnessAsync(level);
      }
    };

    const report = (error: unknown) => console.warn('Could not change the brightness', error);

    raise().catch(report);
    const subscription = AppState.addEventListener('change', (state) => {
      if (state === 'active') raise().catch(report);
      if (state === 'background') restore().catch(report);
    });
    return () => {
      subscription.remove();
      restore().catch(report);
    };
  }, []);
}
