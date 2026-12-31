import { useState } from 'react';
import { StyleSheet, View } from 'react-native';
import { GestureDetector, usePanGesture } from 'react-native-gesture-handler';
import Animated, {
  cancelAnimation,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withSpring,
} from 'react-native-reanimated';
import { scheduleOnRN } from 'react-native-worklets';

import { colors, radius, release, space } from '@/theme';
import { vibrate } from './haptics';
import { Icon } from './icon';
import { Text } from './text';

const KNOB = 56;
const INSET = 4;
/** The share of the track the knob must cross before letting go counts. */
const COMMIT_SHARE = 0.75;
/** Points a second. Letting go while moving back this fast is a change of mind. */
const CHANGE_OF_MIND = -300;

type SlideToCommitProps = { label: string; onCommit: () => void };

/** A slide and not a tap, so a stray touch in a pocket cannot commit anything. */
export function SlideToCommit({ label, onCommit }: SlideToCommitProps) {
  const [width, setWidth] = useState(0);
  const reduceMotion = useReducedMotion();
  const offset = useSharedValue(0);
  const grabbedAt = useSharedValue(0);
  const [committed, setCommitted] = useState(false);
  const travel = Math.max(width - KNOB - INSET * 2, 1);

  const commit = () => {
    setCommitted(true);
    vibrate('light');
    onCommit();
  };

  const pan = usePanGesture({
    testID: 'slide',
    enabled: !committed,
    onActivate: () => {
      'worklet';
      // The knob may still be sliding back, so it is caught where it is.
      cancelAnimation(offset);
      grabbedAt.set(offset.get());
    },
    onUpdate: ({ translationX }) => {
      'worklet';
      offset.set(Math.min(Math.max(grabbedAt.get() + translationX, 0), travel));
    },
    onDeactivate: ({ velocityX, canceled }) => {
      'worklet';
      const commits =
        !canceled && velocityX > CHANGE_OF_MIND && offset.get() > travel * COMMIT_SHARE;
      const target = commits ? travel : 0;
      offset.set(
        reduceMotion ? target : withSpring(target, { ...release, velocity: velocityX })
      );
      if (commits) scheduleOnRN(commit);
    },
  });

  const knobStyle = useAnimatedStyle(() => ({ transform: [{ translateX: offset.get() }] }));
  const labelStyle = useAnimatedStyle(() => ({ opacity: 1 - offset.get() / travel }));

  return (
    <View
      accessible
      role="button"
      accessibilityLabel={label}
      accessibilityActions={[{ name: 'activate' }]}
      onAccessibilityAction={commit}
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
