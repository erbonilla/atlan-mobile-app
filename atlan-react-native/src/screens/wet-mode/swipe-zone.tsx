import { Pressable, StyleSheet, View } from 'react-native';
import { GestureDetector, usePanGesture } from 'react-native-gesture-handler';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Icon, type IconSource } from '@/components/icon';
import { Text } from '@/components/text';
import { bilingual } from '@/core/localization';
import { useLanguage } from '@/state/preferences';
import { colors, space, WET_MODE } from '@/theme';

/** Travel before a touch counts as a swipe. The gesture measures from there on. */
const ACTIVATION = 20;

const TAP_OR_SWIPE = bilingual('tap or swipe', 'toca o desliza');

type SwipeZoneProps = {
  label: string;
  icon: IconSource;
  /** The way to sweep. Right always means "move on". */
  direction: 'left' | 'right';
  /** Coral, for the zone that moves the session on. */
  accented?: boolean;
  /** A Coral wash, to set the zone apart from its neighbour. */
  filled?: boolean;
  onCommit: () => void;
};

/**
 * Takes a tap or a sweep. The sweep is what works with wet hands through a
 * pouch, and its length keeps drops of water from counting.
 */
export function SwipeZone({
  label,
  icon,
  direction,
  accented = false,
  filled = false,
  onCommit,
}: SwipeZoneProps) {
  const language = useLanguage();
  const { bottom } = useSafeAreaInsets();
  const tint = accented ? colors.accent : colors.textSecondary;

  const swipe = usePanGesture({
    minDistance: ACTIVATION,
    runOnJS: true,
    onDeactivate: ({ translationX }) => {
      const travelled = direction === 'right' ? translationX : -translationX;
      if (travelled + ACTIVATION > WET_MODE.swipeDistance) onCommit();
    },
  });

  return (
    <GestureDetector gesture={swipe}>
      <Pressable
        role="button"
        accessibilityLabel={label}
        onPress={onCommit}
        style={({ pressed }) => [
          styles.zone,
          { paddingBottom: bottom },
          filled && styles.filled,
          pressed && styles.pressed,
        ]}>
        <Icon {...icon} size={32} color={tint} />
        <Text variant="h3" shrinkTo={0.6} color={tint} style={styles.label}>
          {label}
        </Text>
        <View style={styles.hint}>
          {direction === 'left' && (
            <Icon name="caretLeft" weight="bold" size={10} color={colors.textMuted} />
          )}
          <Text variant="caption" shrinkTo={0.8}>
            {TAP_OR_SWIPE(language)}
          </Text>
          {direction === 'right' && (
            <Icon name="caretRight" weight="bold" size={10} color={colors.textMuted} />
          )}
        </View>
      </Pressable>
    </GestureDetector>
  );
}

const styles = StyleSheet.create({
  zone: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: space.xs,
    paddingHorizontal: space.xs,
  },
  filled: { backgroundColor: colors.accentWash },
  pressed: { opacity: 0.6 },
  label: { letterSpacing: 1.2 },
  hint: { flexDirection: 'row', alignItems: 'center', gap: 4 },
});
