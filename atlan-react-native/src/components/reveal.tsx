import type { ReactNode } from 'react';
import type { ViewStyle } from 'react-native';
import Animated, { LayoutAnimationConfig, useReducedMotion } from 'react-native-reanimated';

import { fadeIn } from '@/theme';

type RevealProps = { when: boolean; children: ReactNode; style?: ViewStyle };

/** Fades in what a choice adds to the screen. What the screen opened with is simply there. */
export function Reveal({ when, children, style }: RevealProps) {
  const reduceMotion = useReducedMotion();
  return (
    <LayoutAnimationConfig skipEntering>
      {when && (
        <Animated.View entering={reduceMotion ? undefined : fadeIn} style={style}>
          {children}
        </Animated.View>
      )}
    </LayoutAnimationConfig>
  );
}
