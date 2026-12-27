import { useState } from 'react';
import { StyleSheet, View } from 'react-native';
import { GestureDetector, usePanGesture } from 'react-native-gesture-handler';
import Animated, {
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withTiming,
} from 'react-native-reanimated';
import { scheduleOnRN } from 'react-native-worklets';

import { colors, radius, space } from '@/theme';
import { Icon } from './icon';
import { Text } from './text';

const KNOB = 56;
const INSET = 4;
/** The share of the track the knob must cross before letting go counts. */
const COMMIT_SHARE = 0.75;

type SlideToCommitProps = { label: string; onCommit: () => void };

/** A slide and not a tap, so a stray touch in a pocket cannot commit anything. */
export function SlideToCommit({ label, onCommit }: SlideToCommitProps) {
  const [width, setWidth] = useState(0);
  const reduceMotion = useReducedMotion();
  const offset = useSharedValue(0);
  const travel = Math.max(width - KNOB - INSET * 2, 1);

  const pan = usePanGesture({
    onUpdate: ({ translationX }) => {
      'worklet';
      offset.value = Math.min(Math.max(translationX, 0), travel);
    },
    onDeactivate: () => {
      'worklet';
      const commits = offset.value > travel * COMMIT_SHARE;
      const target = commits ? travel : 0;
      offset.value = reduceMotion ? target : withTiming(target, { duration: 300 });
      if (commits) scheduleOnRN(onCommit);
    },
  });

  const knobStyle = useAnimatedStyle(() => ({ transform: [{ translateX: offset.value }] }));
  const labelStyle = useAnimatedStyle(() => ({ opacity: 1 - offset.value / travel }));

  return (
    <View
      accessible
      role="button"
      accessibilityLabel={label}
      accessibilityActions={[{ name: 'activate' }]}
      onAccessibilityAction={onCommit}
      onLayout={(event) => setWidth(event.nativeEvent.layout.width)}
      style={styles.track}>
      <Animated.View style={[styles.label, labelStyle]}>
        <Text variant="button" color={colors.textSecondary} style={styles.labelText}>
          {label}
        </Text>
      </Animated.View>
      <GestureDetector gesture={pan}>
        <Animated.View testID="slide-knob" style={[styles.knob, knobStyle]}>
          <Icon name="caretRight" weight="bold" size={20} color={colors.onAccent} />
        </Animated.View>
      </GestureDetector>
    </View>
  );
}

const styles = StyleSheet.create({
  track: {
    minHeight: KNOB + INSET * 2,
    justifyContent: 'center',
    borderRadius: radius.full,
    borderWidth: 1,
    borderColor: colors.hairline,
    backgroundColor: colors.surfaceSolid,
  },
  // Starts after the knob, which would cover long text.
  label: { paddingLeft: KNOB + space.xs, paddingRight: space.sm, paddingVertical: space.xs },
  labelText: { textAlign: 'center' },
  knob: {
    position: 'absolute',
    left: INSET,
    width: KNOB,
    height: KNOB,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: radius.full,
    backgroundColor: colors.accent,
  },
});
