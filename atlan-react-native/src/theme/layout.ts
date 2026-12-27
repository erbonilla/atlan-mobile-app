/** Spacing, on an 8-point base. */
export const space = { xs: 8, sm: 16, md: 24, lg: 32, xl: 48, xxl: 64 } as const;

/** `md` for buttons and options, `lg` for cards. */
export const radius = { md: 8, lg: 16, full: 9999 } as const;

/** Keeps lines readable on a tablet or an open foldable. A phone never reaches it. */
export const COLUMN = { width: '100%', maxWidth: 640, alignSelf: 'center' } as const;

/** The smallest side of anything that can be tapped, on both platforms. */
export const TOUCH_TARGET = 48;

export const WET_MODE = {
  /** Points a finger must travel, so water drops and goggle straps do nothing. */
  swipeDistance: 120,
  pullDistance: 200,
  headlineMax: 144,
  headlineMin: 72,
  /** Size of the unit next to the number. */
  unitRatio: 0.34,
} as const;
