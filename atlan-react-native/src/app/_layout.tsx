import { DarkTheme, Stack, ThemeProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect } from 'react';
import { AppState, StyleSheet } from 'react-native';
import { GestureHandlerRootView } from 'react-native-gesture-handler';

import { useLargeText } from '@/components/use-large-text';
import { useClassReminders } from '@/state/class-reminders';
import { usePreferences } from '@/state/preferences';
import { useSwapNotificationAnswers } from '@/state/swap-notifications';
import { refreshWeek } from '@/state/training';
import { colors } from '@/theme';
import { useAppFonts } from '@/theme/use-app-fonts';

SplashScreen.preventAutoHideAsync();

/** Dark is the design and not a preference. */
const THEME = {
  ...DarkTheme,
  colors: {
    ...DarkTheme.colors,
    primary: colors.accentText,
    background: colors.background,
    card: colors.background,
    text: colors.text,
    border: colors.hairline,
  },
};

export default function RootLayout() {
  const fontsReady = useAppFonts();
  const { onboarded } = usePreferences();
  const isLargeText = useLargeText();
  useSwapNotificationAnswers();
  useClassReminders();

  useEffect(() => {
    if (fontsReady) SplashScreen.hide();
  }, [fontsReady]);

  useEffect(() => {
    refreshWeek();
    const subscription = AppState.addEventListener('change', (state) => {
      if (state === 'active') refreshWeek();
    });
    return () => subscription.remove();
  }, []);

  if (!fontsReady) return null;

  const sheet = {
    presentation: 'formSheet',
    sheetGrabberVisible: true,
    contentStyle: { backgroundColor: colors.background },
  } as const;

  return (
    <GestureHandlerRootView style={styles.root}>
      <ThemeProvider value={THEME}>
        <StatusBar style="light" />
        <Stack screenOptions={{ headerShown: false }}>
          <Stack.Protected guard={!onboarded}>
            <Stack.Screen name="onboarding" options={{ animation: 'fade' }} />
          </Stack.Protected>
          <Stack.Protected guard={onboarded}>
            <Stack.Screen name="(tabs)" options={{ animation: 'fade' }} />
            <Stack.Screen
              name="why/[key]"
              options={{ ...sheet, sheetAllowedDetents: [0.5, 1] }}
            />
            <Stack.Screen
              name="swap"
              options={{ ...sheet, sheetAllowedDetents: isLargeText ? [1] : [0.8] }}
            />
            <Stack.Screen name="classes" options={{ presentation: 'modal', headerShown: true }} />
            <Stack.Screen name="calibration" options={{ presentation: 'fullScreenModal' }} />
            <Stack.Screen
              name="wet-mode/[id]"
              options={{ presentation: 'fullScreenModal', gestureEnabled: false }}
            />
          </Stack.Protected>
          <Stack.Protected guard={__DEV__ && onboarded}>
            <Stack.Screen name="debug" options={{ headerShown: true, title: 'Debug' }} />
          </Stack.Protected>
        </Stack>
      </ThemeProvider>
    </GestureHandlerRootView>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: colors.background },
});
