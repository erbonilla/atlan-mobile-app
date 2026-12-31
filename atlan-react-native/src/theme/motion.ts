import { cubicBezier, Easing, FadeIn, FadeOut } from 'react-native-reanimated';

/** Quick and exact. Presses, selections and step changes. */
export const precision = {
  transitionDuration: 200,
  transitionTimingFunction: cubicBezier(0.4, 0, 0.2, 1),
} as const;

/** The same curve, for motion that follows a finger or a mount and not a style. */
const EASE = Easing.bezier(0.4, 0, 0.2, 1);

export const settle = { duration: 200, easing: EASE } as const;

/** For a thing let go of. It keeps the finger's speed and never overshoots. */
export const release = { duration: 300, dampingRatio: 1, overshootClamping: true } as const;

/** Leaving is quicker than arriving: the athlete has already moved on. */
export const fadeIn = FadeIn.duration(200).easing(EASE);
export const fadeOut = FadeOut.duration(150).easing(EASE);

/** A resting button floats this far up, and lands when pressed. */
export const PRESS_OFFSET = -2;
