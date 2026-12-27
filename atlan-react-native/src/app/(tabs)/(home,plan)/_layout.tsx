import { Stack } from 'expo-router';

import { bilingual } from '@/core/localization';
import { useLanguage } from '@/state/preferences';
import { colors } from '@/theme';

const BACK = bilingual('Back', 'Atrás');

/** Home and Plan each keep their own stack, so the tab bar stays under a session. */
export default function SessionStackLayout() {
  const language = useLanguage();
  return (
    <Stack
      screenOptions={{
        headerShown: false,
        contentStyle: { backgroundColor: colors.background },
      }}>
      <Stack.Screen
        name="session/[id]"
        options={{
          headerShown: true,
          title: '',
          // Not shown, but read aloud. Otherwise it is the route's file name.
          headerBackTitle: BACK(language),
          headerBackButtonDisplayMode: 'minimal',
          headerShadowVisible: false,
          headerTintColor: colors.accentText,
          headerStyle: { backgroundColor: colors.background },
        }}
      />
    </Stack>
  );
}
