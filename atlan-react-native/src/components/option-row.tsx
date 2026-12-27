import { Pressable, StyleSheet, View } from 'react-native';

import { colors, radius, space, TOUCH_TARGET } from '@/theme';
import { Text } from './text';

type OptionRowProps = {
  title: string;
  detail?: string;
  selected: boolean;
  onPress: () => void;
  /** `checkbox` where several can be chosen. */
  role?: 'radio' | 'checkbox';
  disabled?: boolean;
  accessibilityLabel?: string;
};

/** Marked with a filled ring, not a tick: there is nothing to get right here. */
export function OptionRow({
  title,
  detail,
  selected,
  onPress,
  role = 'radio',
  disabled = false,
  accessibilityLabel,
}: OptionRowProps) {
  return (
    <Pressable
      role={role}
      aria-checked={selected}
      accessibilityLabel={accessibilityLabel}
      disabled={disabled}
      onPress={onPress}
      style={({ pressed }) => [
        styles.row,
        (selected || pressed) && styles.selected,
        disabled && styles.disabled,
      ]}>
      <View style={[styles.ring, selected && styles.ringSelected]} />
      <Text style={styles.title}>{title}</Text>
      {detail && <Text variant="caption">{detail}</Text>}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: {
    minHeight: TOUCH_TARGET,
    flexDirection: 'row',
    alignItems: 'center',
    gap: space.sm,
    paddingHorizontal: space.sm,
    paddingVertical: 12,
    borderRadius: radius.md,
    borderCurve: 'continuous',
    backgroundColor: colors.surface,
  },
  selected: { backgroundColor: colors.selected },
  disabled: { opacity: 0.5 },
  ring: {
    width: 18,
    height: 18,
    borderRadius: radius.full,
    borderWidth: 1,
    borderColor: colors.textMuted,
  },
  ringSelected: { borderWidth: 6, borderColor: colors.accentSecondary },
  title: { flex: 1 },
});
