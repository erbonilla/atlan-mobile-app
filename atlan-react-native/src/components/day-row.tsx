import { useRouter } from 'expo-router';
import { Pressable, StyleSheet, useWindowDimensions, View } from 'react-native';

import { DISCIPLINE_NAMES, sessionTitle, STATE_LABELS } from '@/core/copy';
import { isSameDay } from '@/core/days';
import { formatDate } from '@/core/localization';
import { formatDistance } from '@/core/measures';
import type { Session } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { colors, radius, space, TOUCH_TARGET } from '@/theme';
import { DisciplineIcon } from './discipline-icon';
import { Icon } from './icon';
import { Text } from './text';

/** A done day turns Teal. A skipped one is muted, never red. */
function iconColor({ state }: Session, isToday: boolean): string {
  switch (state) {
    case 'completed':
    case 'swapped':
      return colors.accentSecondary;
    case 'skipped':
      return colors.textMuted;
    case 'planned':
    case 'inProgress':
      return isToday ? colors.accent : colors.textSecondary;
  }
}

export function DayRow({ session, now }: { session: Session; now: number }) {
  const router = useRouter();
  const language = useLanguage();
  const { fontScale } = useWindowDimensions();
  const isToday = isSameDay(session.date, now);
  const isRest = session.discipline === 'rest';
  const details = [
    DISCIPLINE_NAMES[session.discipline](language),
    session.distance && formatDistance(session.distance),
    STATE_LABELS[session.state]?.(language),
  ];

  const content = (
    <>
      <View style={[styles.day, { width: 36 * fontScale }]}>
        <Text
          variant="caption"
          color={isToday ? colors.accent : undefined}
          style={styles.weekday}>
          {formatDate(session.date, language, { weekday: 'short' })}
        </Text>
        <Text variant="metric" size={17}>
          {formatDate(session.date, language, { day: 'numeric' })}
        </Text>
      </View>
      <DisciplineIcon discipline={session.discipline} color={iconColor(session, isToday)} />
      <View style={styles.words}>
        <Text singleLine shrinkTo={0.75}>
          {sessionTitle(session, language)}
        </Text>
        <Text variant="caption" singleLine shrinkTo={0.8}>
          {details.filter(Boolean).join(' · ')}
        </Text>
      </View>
      {!isRest && <Icon name="caretRight" size={12} color={colors.textMuted} />}
    </>
  );

  const rowStyle = [styles.row, isRest && styles.rest, isToday && styles.today];

  // Rest is a day, not a link: there is nothing to open.
  if (isRest) {
    return (
      <View accessible style={rowStyle}>
        {content}
      </View>
    );
  }
  return (
    <Pressable
      role="button"
      onPress={() =>
        router.navigate({ pathname: '/(tabs)/(plan)/session/[id]', params: { id: session.id } })
      }
      style={({ pressed }) => [rowStyle, pressed && styles.pressed]}>
      {content}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: {
    minHeight: TOUCH_TARGET,
    flexDirection: 'row',
    alignItems: 'center',
    gap: space.sm,
    padding: space.sm,
    borderRadius: radius.lg,
    borderCurve: 'continuous',
    borderWidth: 1,
    borderColor: colors.hairline,
    backgroundColor: colors.surface,
  },
  rest: { backgroundColor: colors.surfaceQuiet },
  today: { borderColor: colors.accent },
  pressed: { backgroundColor: colors.surfaceSolid },
  day: { alignItems: 'center', gap: 2 },
  weekday: { textTransform: 'uppercase' },
  words: { flex: 1, gap: 2 },
});
