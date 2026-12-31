import { Pressable, StyleSheet, View } from 'react-native';
import { GestureDetector, usePanGesture } from 'react-native-gesture-handler';
import Animated, {
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withTiming,
} from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { scheduleOnRN } from 'react-native-worklets';

import { Icon, type IconSource } from '@/components/icon';
import { Text } from '@/components/text';
import { bilingual } from '@/core/localization';
import { useLanguage } from '@/state/preferences';
import { colors, settle, space, WET_MODE } from '@/theme';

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
 * pouch, and its length keeps drops of water from counting. The zone fills as
 * the finger travels: full means that letting go counts.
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

  const reduceMotion = useReducedMotion();
  /** From 0 to 1, where 1 is far enough. */
  const progress = useSharedValue(0);
  const sign = direction === 'right' ? 1 : -1;

  const swipe = usePanGesture({
    testID: `swipe-${direction}`,
    minDistance: ACTIVATION,
    onUpdate: ({ translationX }) => {
      'worklet';
      const travelled = translationX * sign + ACTIVATION;
      progress.set(Math.min(Math.max(travelled / WET_MODE.swipeDistance, 0), 1));
    },
    onDeactivate: ({ translationX, canceled }) => {
      'worklet';
      progress.set(reduceMotion ? 0 : withTiming(0, settle));
      // The phone took the touch, for a call or a notification. Nobody let go.
      if (canceled) return;
      if (translationX * sign + ACTIVATION > WET_MODE.swipeDistance) scheduleOnRN(onCommit);
    },
  });

  const fillStyle = useAnimatedStyle(() => ({ transform: [{ scaleX: progress.get() }] }));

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
        <Animated.View
          testID={`swipe-fill-${direction}`}
          pointerEvents="none"
          style={[
            styles.fill,
            {
              transformOrigin: direction === 'right' ? 'left' : 'right',
              backgroundColor: accented ? colors.accentWash : colors.chip,
            },
            fillStyle,
          ]}
        />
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
  fill: { ...StyleSheet.absoluteFill },
  filled: { backgroundColor: colors.accentWash },
  pressed: { opacity: 0.6 },
  label: { letterSpacing: 1.2 },
  hint: { flexDirection: 'row', alignItems: 'center', gap: 4 },
});
