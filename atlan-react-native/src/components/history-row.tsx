import { StyleSheet, View } from 'react-native';

import { sessionTitle, STATE_LABELS } from '@/core/copy';
import { formatDate, LONG_DAY } from '@/core/localization';
import { formatDistance } from '@/core/measures';
import { completedDistance, type Session } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { colors, radius, space, TOUCH_TARGET } from '@/theme';
import { DisciplineIcon } from './discipline-icon';
import { Text } from './text';

export function HistoryRow({ session }: { session: Session }) {
  const language = useLanguage();
  // What was done, or what was planned for one that was skipped.
  const distance = session.state === 'completed' ? completedDistance(session) : session.distance;

  return (
    <View accessible style={styles.row}>
      <DisciplineIcon
        discipline={session.discipline}
        color={session.state === 'skipped' ? colors.textMuted : colors.accentSecondary}
      />
      <View style={styles.words}>
        <Text variant="caption">{formatDate(session.date, language, LONG_DAY)}</Text>
        <Text singleLine shrinkTo={0.75}>
          {sessionTitle(session, language)}
        </Text>
      </View>
      <View style={styles.result}>
        {distance && <Text variant="metric">{formatDistance(distance)}</Text>}
        <Text variant="caption">{STATE_LABELS[session.state]?.(language)}</Text>
      </View>
    </View>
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
  words: { flex: 1, gap: 2 },
  result: { alignItems: 'flex-end', gap: 2 },
});
