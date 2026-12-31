import { Stack, useRouter } from 'expo-router';
import { Pressable, StyleSheet } from 'react-native';

import { Text } from '@/components/text';
import { bilingual } from '@/core/localization';
import { ClassPickerScreen } from '@/screens/class-picker-screen';
import { useLanguage } from '@/state/preferences';
import { colors, TOUCH_TARGET } from '@/theme';

const CLOSE = bilingual('Close', 'Cerrar');

export default function ClassesRoute() {
  const router = useRouter();
  const language = useLanguage();
  return (
    <>
      <Stack.Screen
        options={{
          title: '',
          headerShadowVisible: false,
          headerBackVisible: false,
          headerStyle: { backgroundColor: colors.background },
          headerRight: () => (
            <Pressable
              role="button"
              onPress={() => router.back()}
              style={({ pressed }) => [styles.close, pressed && styles.pressed]}>
              <Text color={colors.accentText} maxFontSizeMultiplier={1.5}>
                {CLOSE(language)}
              </Text>
            </Pressable>
          ),
        }}
      />
      <ClassPickerScreen />
    </>
  );
}

const styles = StyleSheet.create({
  close: {
    minWidth: TOUCH_TARGET,
    minHeight: TOUCH_TARGET,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 8,
  },
  pressed: { opacity: 0.6 },
});
