import type { TextProps, TextStyle } from 'react-native';

import { colors } from './colors';

/**
 * Outfit is for the wordmark only. Montserrat is for headings and controls, and
 * is always uppercase. Lato is for reading. Roboto Mono is for measured values.
 */
export const fonts = {
  wordmark: 'Outfit_700Bold',
  heading: 'Montserrat_700Bold',
  headingHeavy: 'Montserrat_800ExtraBold',
  body: 'Lato_400Regular',
  bodyBold: 'Lato_700Bold',
  bodyItalic: 'Lato_400Regular_Italic',
  metric: 'RobotoMono_400Regular',
} as const;

type TextRole = {
  style: TextStyle;
  /** Which iOS text style this follows when the athlete changes the text size. */
  ramp: TextProps['dynamicTypeRamp'];
};

const heading = (fontSize: number, fontFamily: string): TextStyle => ({
  fontFamily,
  fontSize,
  letterSpacing: -0.32,
  textTransform: 'uppercase',
  color: colors.text,
});

export const textRoles = {
  h1: { style: heading(32, fonts.headingHeavy), ramp: 'title1' },
  h2: { style: heading(24, fonts.heading), ramp: 'title2' },
  h3: { style: heading(20, fonts.heading), ramp: 'title3' },
  eyebrow: {
    style: {
      fontFamily: fonts.heading,
      fontSize: 12,
      letterSpacing: 0.96,
      textTransform: 'uppercase',
      color: colors.accentText,
    },
    ramp: 'caption1',
  },
  button: {
    style: {
      fontFamily: fonts.heading,
      fontSize: 15,
      letterSpacing: 0.6,
      textTransform: 'uppercase',
      color: colors.text,
    },
    ramp: 'headline',
  },
  body: {
    style: { fontFamily: fonts.body, fontSize: 16, color: colors.text },
    ramp: 'body',
  },
  small: {
    style: { fontFamily: fonts.body, fontSize: 14, color: colors.textSecondary },
    ramp: 'subheadline',
  },
  caption: {
    style: { fontFamily: fonts.body, fontSize: 12, color: colors.textMuted },
    ramp: 'caption1',
  },
  metric: {
    style: {
      fontFamily: fonts.metric,
      fontSize: 15,
      fontVariant: ['tabular-nums'],
      color: colors.text,
    },
    ramp: 'body',
  },
} satisfies Record<string, TextRole>;

export type TextRoleName = keyof typeof textRoles;
