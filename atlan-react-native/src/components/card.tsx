import { StyleSheet, View, type ViewProps } from 'react-native';

import { colors, radius, space } from '@/theme';

type CardProps = ViewProps & { subtle?: boolean };

export function Card({ subtle = false, style, ...props }: CardProps) {
  return <View {...props} style={[styles.card, subtle && styles.subtle, style]} />;
}

/** Blocks of rows that share one border, with a hairline between them. */
export function RowGroup({ style, ...props }: ViewProps) {
  return <View {...props} style={[styles.group, style]} />;
}

const styles = StyleSheet.create({
  card: {
    padding: space.md,
    borderRadius: radius.lg,
    borderCurve: 'continuous',
    borderWidth: 1,
    borderColor: colors.hairline,
    backgroundColor: colors.glass,
    boxShadow: `inset 0 1px 0 ${colors.glassLip}`,
  },
  subtle: { padding: space.sm, backgroundColor: colors.glassSubtle },
  group: {
    gap: 1,
    borderRadius: radius.lg,
    borderCurve: 'continuous',
    borderWidth: 1,
    borderColor: colors.hairline,
    overflow: 'hidden',
  },
});
