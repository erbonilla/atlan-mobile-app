import { useState } from 'react';
import { Pressable, StyleSheet, type PressableProps } from 'react-native';
import Animated, { useReducedMotion } from 'react-native-reanimated';

import { colors, fills, precision, PRESS_OFFSET, radius, shadows, space, TOUCH_TARGET } from '@/theme';
import { Icon, type IconSource } from './icon';
import { Text } from './text';

export type ButtonProps = {
  title: string;
  onPress: () => void;
  /** Primary is Coral, and a screen has at most one. */
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost';
  icon?: IconSource;
  disabled?: boolean;
  /** `link` for a button that leaves the app. */
  role?: Extract<PressableProps['role'], 'button' | 'link'>;
};

export function Button({
  title,
  onPress,
  variant = 'primary',
  icon,
  disabled = false,
  role = 'button',
}: ButtonProps) {
  const [pressed, setPressed] = useState(false);
  const reduceMotion = useReducedMotion();
  const fill = disabled ? fills.disabled : fills[variant];
  const isRaised = !disabled && !pressed;
  const hasSurface = fill.background !== 'transparent';

  return (
    <Pressable
      role={role}
      disabled={disabled}
      onPress={onPress}
      onPressIn={() => setPressed(true)}
      onPressOut={() => setPressed(false)}>
      <Animated.View
        style={[
          styles.button,
          {
            backgroundColor: pressed ? fill.pressed : fill.background,
            boxShadow: hasSurface ? (isRaised ? shadows.medium : shadows.small) : undefined,
            transform: [{ translateY: isRaised ? PRESS_OFFSET : 0 }],
          },
          variant === 'outline' && !disabled && styles.outline,
          !reduceMotion && { ...precision, transitionProperty: ['transform', 'backgroundColor'] },
        ]}>
        <Text variant="button" color={fill.foreground} style={styles.title}>
          {title}
        </Text>
        {icon && <Icon {...icon} size={16} color={fill.foreground} />}
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  button: {
    minHeight: TOUCH_TARGET,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: space.xs,
    paddingHorizontal: space.md,
    paddingVertical: space.xs,
    borderRadius: radius.md,
    borderCurve: 'continuous',
  },
  outline: { borderWidth: 1.5, borderColor: colors.accentSecondary },
  title: { flexShrink: 1, textAlign: 'center' },
});
