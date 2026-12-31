import { useRouter } from 'expo-router';
import { Pressable, StyleSheet, View, type ViewStyle } from 'react-native';

import { bilingual } from '@/core/localization';
import { useLanguage } from '@/state/preferences';
import { colors, radius, TOUCH_TARGET } from '@/theme';
import { Icon } from './icon';

const COPY = {
  why: bilingual('Why', 'Por qué'),
  hint: bilingual(
    'Explains the reasoning, with a source',
    'Explica el razonamiento, con una fuente'
  ),
};

type WhyButtonProps = {
  rationaleKey: string;
  /** What is being explained, so several of these can be told apart by ear. */
  topic: string;
  style?: ViewStyle;
};

/** Outlined in Teal, never Coral: easy to ignore, and there when wanted. */
export function WhyButton({ rationaleKey, topic, style }: WhyButtonProps) {
  const router = useRouter();
  const language = useLanguage();
  return (
    <Pressable
      role="button"
      accessibilityLabel={`${COPY.why(language)}, ${topic}`}
      accessibilityHint={COPY.hint(language)}
      onPress={() => router.navigate({ pathname: '/why/[key]', params: { key: rationaleKey } })}
      style={({ pressed }) => [styles.target, pressed && styles.pressed, style]}>
      <View style={styles.circle}>
        <Icon name="why" weight="bold" size={12} color={colors.accentSecondary} />
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  target: {
    width: TOUCH_TARGET,
    height: TOUCH_TARGET,
    alignItems: 'center',
    justifyContent: 'center',
  },
  pressed: { opacity: 0.6 },
  circle: {
    width: 22,
    height: 22,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: radius.full,
    borderWidth: 1,
    borderColor: colors.accentSecondary,
  },
});
