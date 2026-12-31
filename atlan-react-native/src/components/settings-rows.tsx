import type { ReactNode } from 'react';
import { Pressable, StyleSheet, Switch, View } from 'react-native';

import { bilingual } from '@/core/localization';
import { useLanguage } from '@/state/preferences';
import { colors, radius, space, TOUCH_TARGET } from '@/theme';
import { AdaptiveRow } from './adaptive-row';
import { Card } from './card';
import { vibrateStep } from './haptics';
import { Icon } from './icon';
import { Text } from './text';

const COPY = {
  increase: bilingual('Increase', 'Aumentar'),
  decrease: bilingual('Decrease', 'Disminuir'),
};

export function SettingsSection({ title, children }: { title: string; children: ReactNode }) {
  return (
    <View style={styles.section}>
      <Text variant="eyebrow" role="heading">
        {title}
      </Text>
      <Card subtle style={styles.card}>
        {children}
      </Card>
    </View>
  );
}

export function SettingsNote({ children }: { children: string }) {
  return (
    <Text variant="caption" style={styles.note}>
      {children}
    </Text>
  );
}

function Words({ title, detail }: { title: string; detail?: string }) {
  return (
    <View style={styles.words}>
      <Text>{title}</Text>
      {detail && <Text variant="caption">{detail}</Text>}
    </View>
  );
}

type SwitchRowProps = {
  title: string;
  detail: string;
  value: boolean;
  onChange: (value: boolean) => void;
};

/** The whole row turns the switch, and is read aloud as one control. */
export function SwitchRow({ title, detail, value, onChange }: SwitchRowProps) {
  return (
    <Pressable
      role="switch"
      aria-checked={value}
      accessibilityLabel={title}
      accessibilityHint={detail}
      onPress={() => onChange(!value)}
      style={({ pressed }) => [styles.row, pressed && styles.pressed]}>
      <Words title={title} detail={detail} />
      <View pointerEvents="none" aria-hidden>
        <Switch
          value={value}
          trackColor={{ true: colors.controlOn, false: colors.trackAhead }}
          thumbColor={colors.text}
          ios_backgroundColor={colors.trackAhead}
        />
      </View>
    </Pressable>
  );
}

export function ActionRow({
  title,
  detail,
  hint,
  onPress,
}: {
  title: string;
  detail: string;
  hint: string;
  onPress: () => void;
}) {
  return (
    <Pressable
      role="button"
      accessibilityHint={hint}
      onPress={onPress}
      style={({ pressed }) => [styles.row, pressed && styles.pressed]}>
      <Words title={title} detail={detail} />
      <Icon name="caretRight" size={14} color={colors.accentSecondary} />
    </Pressable>
  );
}

export function ValueRow({ title, value, note }: { title: string; value: string; note?: string }) {
  return (
    <View accessible style={[styles.row, styles.valueRow]}>
      <View style={styles.value}>
        <Text style={styles.valueTitle}>{title}</Text>
        <Text variant="metric" color={colors.textSecondary}>
          {value}
        </Text>
      </View>
      {note && <Text variant="caption">{note}</Text>}
    </View>
  );
}

type StepperRowProps = {
  title: string;
  value: number;
  step: number;
  min: number;
  max: number;
  format: (value: number) => string;
  onChange: (value: number) => void;
};

/** Two full-size buttons, because a native stepper's halves are too small to hit. */
export function StepperRow({ title, value, step, min, max, format, onChange }: StepperRowProps) {
  const language = useLanguage();
  const label = format(value);

  const stepButton = (sign: '−' | '+', change: number, name: string) => {
    const enabled = value + change >= min && value + change <= max;
    return (
      <Pressable
        role="button"
        accessibilityLabel={`${name}, ${title}`}
        accessibilityValue={{ text: label }}
        disabled={!enabled}
        onPress={() => {
          vibrateStep();
          onChange(value + change);
        }}
        style={({ pressed }) => [styles.stepButton, pressed && styles.pressed]}>
        <Text
          variant="h3"
          color={enabled ? colors.accentText : colors.textMuted}
          maxFontSizeMultiplier={1.5}>
          {sign}
        </Text>
      </Pressable>
    );
  };

  return (
    <AdaptiveRow style={styles.stepper}>
      <Text style={styles.stepperTitle}>{title}</Text>
      <View style={styles.stepperControls}>
        {stepButton('−', -step, COPY.decrease(language))}
        <Text variant="metric" size={17} shrinkTo={0.7} style={styles.stepperValue}>
          {label}
        </Text>
        {stepButton('+', step, COPY.increase(language))}
      </View>
    </AdaptiveRow>
  );
}

const styles = StyleSheet.create({
  section: { gap: space.xs },
  card: { paddingHorizontal: 0, paddingVertical: space.xs },
  note: { paddingHorizontal: space.sm, paddingBottom: space.xs },
  row: {
    minHeight: TOUCH_TARGET,
    flexDirection: 'row',
    alignItems: 'center',
    gap: space.sm,
    paddingHorizontal: space.sm,
    paddingVertical: space.xs,
  },
  words: { flex: 1, gap: 2 },
  valueRow: { flexDirection: 'column', alignItems: 'stretch', justifyContent: 'center', gap: 4 },
  value: { flexDirection: 'row', alignItems: 'center', gap: space.sm },
  valueTitle: { flex: 1 },
  stepper: {
    minHeight: TOUCH_TARGET,
    paddingHorizontal: space.sm,
    paddingVertical: space.xs,
  },
  stepperTitle: { flexGrow: 1, flexShrink: 1 },
  stepperControls: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'flex-end',
    gap: space.xs,
  },
  stepperValue: { minWidth: 96, textAlign: 'center' },
  stepButton: {
    width: TOUCH_TARGET,
    height: TOUCH_TARGET,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: radius.full,
    backgroundColor: colors.chip,
  },
  pressed: { opacity: 0.6 },
});
