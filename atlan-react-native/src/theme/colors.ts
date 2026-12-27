/** The only place in the app where a colour value may appear. */
export const palette = {
  // The four locked brand colours.
  abyssNavy: '#0B2A3C',
  tideTeal: '#0E8A9A',
  coralSpark: '#FF6A3D',
  foam: '#ECF7F8',

  // Derived from them.
  coralDark: '#E0552D',
  tealDark: '#0A6B78',
  abyssLight: '#0F3A50',
  tealBright: '#3BAFC0',
  foamMuted: '#9BB5BA',
  /** Wet Mode only: Foam on this is 16.25:1, for reading in full sun. */
  abyssDeep: '#061A26',
} as const;

/** `alpha` from 0 to 1. */
export function withAlpha(hex: string, alpha: number): string {
  const channel = (start: number) => parseInt(hex.slice(start, start + 2), 16);
  return `rgba(${channel(1)}, ${channel(3)}, ${channel(5)}, ${alpha})`;
}

export const colors = {
  background: palette.abyssNavy,
  surfaceDeep: palette.abyssDeep,
  /** Rows, option lists and data blocks. */
  surface: withAlpha(palette.abyssLight, 0.5),
  surfaceQuiet: withAlpha(palette.abyssLight, 0.25),
  surfaceSolid: palette.abyssLight,
  /** Cards. Native blur is wasted on a flat canvas, so this is its result. */
  glass: withAlpha(palette.foam, 0.035),
  glassSubtle: withAlpha(palette.foam, 0.055),
  glassLip: withAlpha(palette.foam, 0.1),
  selected: withAlpha(palette.tideTeal, 0.1),
  chip: withAlpha(palette.foam, 0.08),
  trackAhead: withAlpha(palette.foam, 0.15),

  text: palette.foam,
  textSecondary: withAlpha(palette.foam, 0.72),
  textMuted: palette.foamMuted,

  /** Coral marks the one productive action on a screen. */
  accent: palette.coralSpark,
  accentWash: withAlpha(palette.coralSpark, 0.16),
  /** Borders, icons and lines. For words use `accentText`. */
  accentSecondary: palette.tideTeal,
  accentSecondaryDim: withAlpha(palette.tideTeal, 0.3),
  accentText: palette.tealBright,
  onAccent: palette.abyssNavy,

  hairline: withAlpha(palette.tideTeal, 0.2),
  hairlineStrong: withAlpha(palette.tideTeal, 0.4),
  controlOn: palette.tealDark,
  panel: withAlpha(palette.abyssDeep, 0.97),
} as const;

/** Buttons never choose their own label colour. Each pairing has a contrast test. */
export const fills = {
  /** Coral stays Coral when pressed: the label would fail on Coral Dark. */
  primary: {
    background: palette.coralSpark,
    foreground: palette.abyssNavy,
    pressed: palette.coralSpark,
  },
  secondary: {
    background: palette.tealDark,
    foreground: palette.foam,
    pressed: palette.abyssLight,
  },
  outline: {
    background: 'transparent',
    foreground: palette.foam,
    pressed: withAlpha(palette.tideTeal, 0.1),
  },
  ghost: {
    background: 'transparent',
    foreground: palette.foam,
    pressed: withAlpha(palette.foam, 0.08),
  },
  /** Its own pairing, because a faded Coral drops the label below AA. */
  disabled: {
    background: palette.abyssLight,
    foreground: palette.foamMuted,
    pressed: palette.abyssLight,
  },
} as const;

export const shadows = {
  small: `0 1px 2px ${withAlpha('#000000', 0.05)}`,
  medium: `0 4px 12px ${withAlpha('#000000', 0.12)}`,
} as const;
