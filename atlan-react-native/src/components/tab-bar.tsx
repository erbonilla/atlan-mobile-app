import type { MaterialTopTabBarProps } from 'expo-router/js-top-tabs';
import { Pressable, StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { bilingual, type Bilingual } from '@/core/localization';
import { useLanguage } from '@/state/preferences';
import { colors, radius, space, TOUCH_TARGET } from '@/theme';
import { Icon, type IconSource } from './icon';
import { Text } from './text';

type TabIcon = Extract<IconSource['name'], 'home' | 'plan' | 'history' | 'settings'>;

/** Four roots, and no more. By route name, in the order they are declared. */
const TABS: Record<string, { title: Bilingual; icon: TabIcon }> = {
  '(home)': { title: bilingual('Home', 'Inicio'), icon: 'home' },
  '(plan)': { title: bilingual('Plan', 'Plan'), icon: 'plan' },
  history: { title: bilingual('History', 'Historial'), icon: 'history' },
  settings: { title: bilingual('Settings', 'Ajustes'), icon: 'settings' },
};

export function TabBar({ state, emitter, navigateToTab }: MaterialTopTabBarProps) {
  const language = useLanguage();
  const { bottom } = useSafeAreaInsets();

  return (
    <View role="tablist" style={[styles.bar, { paddingBottom: Math.max(bottom, space.xs) }]}>
      {state.routes.map((route, index) => {
        const { title, icon } = TABS[route.name];
        const selected = state.index === index;

        const open = () => {
          const event = emitter.emit({
            type: 'tabPress',
            target: route.key,
            canPreventDefault: true,
          });
          if (!selected && !event.defaultPrevented) navigateToTab(route.key);
        };

        // Colour, icon weight and the mark all change, so colour is never the only sign.
        return (
          <Pressable
            key={route.key}
            role="tab"
            aria-selected={selected}
            accessibilityLabel={title(language)}
            onPress={open}
            style={styles.tab}>
            <Icon
              name={icon}
              weight={selected ? 'fill' : 'regular'}
              color={selected ? colors.accentSecondary : colors.textMuted}
            />
            <Text
              variant="caption"
              color={selected ? colors.text : colors.textMuted}
              maxFontSizeMultiplier={16 / 12}
              shrinkTo={0.8}
              style={styles.title}>
              {title(language)}
            </Text>
            <View style={[styles.mark, selected && styles.markSelected]} />
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  bar: {
    flexDirection: 'row',
    paddingTop: space.xs,
    borderTopWidth: 1,
    borderTopColor: colors.hairline,
    backgroundColor: colors.background,
  },
  tab: { flex: 1, minHeight: TOUCH_TARGET, alignItems: 'center', gap: 4 },
  title: { textTransform: 'uppercase', letterSpacing: 0.8 },
  mark: { width: 16, height: 2, borderRadius: radius.full },
  markSelected: { backgroundColor: colors.accentSecondary },
});
