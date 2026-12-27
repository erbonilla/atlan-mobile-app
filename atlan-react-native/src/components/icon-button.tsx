import { Pressable, StyleSheet, type PressableProps } from 'react-native';

import { colors, TOUCH_TARGET } from '@/theme';
import { Icon, type IconSource } from './icon';

type IconButtonProps = Omit<PressableProps, 'children' | 'style'> & {
  /** Read aloud, since there are no words to see. */
  label: string;
  icon: IconSource;
  size?: number;
};

export function IconButton({ label, icon, size = 16, ...props }: IconButtonProps) {
  return (
    <Pressable
      role="button"
      accessibilityLabel={label}
      {...props}
      style={({ pressed }) => [styles.button, pressed && styles.pressed]}>
      <Icon {...icon} size={size} color={colors.textSecondary} />
    </Pressable>
  );
}

const styles = StyleSheet.create({
  button: {
    width: TOUCH_TARGET,
    height: TOUCH_TARGET,
    alignItems: 'center',
    justifyContent: 'center',
  },
  pressed: { opacity: 0.6 },
});
