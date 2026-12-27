import { Text as NativeText, type TextProps as NativeTextProps } from 'react-native';

import { textRoles, type TextRoleName } from '@/theme';
import { useLargeText } from './use-large-text';

type TextProps = NativeTextProps & {
  variant?: TextRoleName;
  color?: string;
  /** Point size, for metrics. Every other role has one size. */
  size?: number;
  /** Shrinks to this share of its size rather than being cut off. One line only. */
  shrinkTo?: number;
  /** One line, except at the large accessibility sizes, where it wraps. */
  singleLine?: boolean;
};

export function Text({
  variant = 'body',
  color,
  size,
  shrinkTo,
  singleLine = false,
  style,
  ...props
}: TextProps) {
  const { style: roleStyle, ramp } = textRoles[variant];
  const wraps = useLargeText() && singleLine;
  const isOneLine = !wraps && (singleLine || shrinkTo !== undefined);

  return (
    <NativeText
      dynamicTypeRamp={ramp}
      numberOfLines={isOneLine ? 1 : undefined}
      adjustsFontSizeToFit={isOneLine && shrinkTo !== undefined}
      minimumFontScale={isOneLine ? shrinkTo : undefined}
      {...props}
      style={[roleStyle, size !== undefined && { fontSize: size }, color && { color }, style]}
    />
  );
}
