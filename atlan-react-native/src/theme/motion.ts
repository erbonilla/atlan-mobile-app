import { cubicBezier } from 'react-native-reanimated';

/** Quick and exact. Presses, selections and step changes. */
export const precision = {
  transitionDuration: 200,
  transitionTimingFunction: cubicBezier(0.4, 0, 0.2, 1),
} as const;

/** A resting button floats this far up, and lands when pressed. */
export const PRESS_OFFSET = -2;
