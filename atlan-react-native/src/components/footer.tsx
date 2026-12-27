import type { ReactNode } from 'react';
import { StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { colors, space } from '@/theme';

/** Holds the main action below a scroll view, on its own surface. */
export function Footer({ children }: { children: ReactNode }) {
  const { bottom } = useSafeAreaInsets();
  return <View style={[styles.footer, { paddingBottom: bottom + space.sm }]}>{children}</View>;
}

const styles = StyleSheet.create({
  footer: {
    paddingTop: space.md,
    paddingHorizontal: space.md,
    borderTopWidth: 1,
    borderTopColor: colors.hairline,
    backgroundColor: colors.background,
  },
});
