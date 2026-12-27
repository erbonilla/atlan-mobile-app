import { useScrollToTop } from 'expo-router';
import { useRef, type ReactNode } from 'react';
import { ScrollView, StyleSheet, View, type ScrollViewInstance } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { colors, COLUMN, space } from '@/theme';
import { Text } from './text';

type ScreenProps = {
  children: ReactNode;
  /** Off under a native header, which already clears the status bar. */
  clearsStatusBar?: boolean;
  testID?: string;
};

/** A scrolling page with the app's margins. Tapping its own tab returns it to the top. */
export function Screen({ children, clearsStatusBar = true, testID }: ScreenProps) {
  const { top } = useSafeAreaInsets();
  const scroll = useRef<ScrollViewInstance>(null);
  useScrollToTop(scroll);

  return (
    <View style={[styles.fill, clearsStatusBar && { paddingTop: top }]}>
      <ScrollView ref={scroll} testID={testID} contentContainerStyle={styles.page}>
        {children}
      </ScrollView>
    </View>
  );
}

export function ScreenTitle({
  eyebrow,
  title,
  detail,
}: {
  eyebrow: string;
  title: string;
  detail?: string;
}) {
  return (
    <View style={styles.title}>
      <Text variant="eyebrow">{eyebrow}</Text>
      <Text variant="h2" role="heading">
        {title}
      </Text>
      {detail && <Text variant="small">{detail}</Text>}
    </View>
  );
}

/** Fills the screen while its content fits, and scrolls when text is too large. */
export function FillingScroll({ children }: { children: ReactNode }) {
  return (
    <ScrollView alwaysBounceVertical={false} contentContainerStyle={styles.filling}>
      {children}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1, backgroundColor: colors.background },
  page: {
    ...COLUMN,
    gap: space.lg,
    paddingTop: space.sm,
    paddingHorizontal: space.md,
    paddingBottom: space.xxl,
  },
  title: { gap: space.xs },
  filling: { ...COLUMN, flexGrow: 1, gap: space.md, padding: space.md },
});
