import { Stack } from 'expo-router';

import { colors } from '@/theme';

/** Home and Plan each keep their own stack, so the tab bar stays under a session. */
export default function SessionStackLayout() {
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
          headerBackButtonDisplayMode: 'minimal',
          headerShadowVisible: false,
          headerTintColor: colors.accentText,
          headerStyle: { backgroundColor: colors.background },
        }}
      />
    </Stack>
  );
}
