import { StyleSheet, View } from 'react-native';

import { AdaptiveRow } from '@/components/adaptive-row';
import { Card } from '@/components/card';
import { CoachCard } from '@/components/coach-card';
import { HistoryRow } from '@/components/history-row';
import { Screen, ScreenTitle } from '@/components/screen';
import { Text } from '@/components/text';
import { bilingual, formatDate } from '@/core/localization';
import { formatClock, formatDistance, inMeters, meters } from '@/core/measures';
import { completedDistance, completedDuration, isRecorded, type Session } from '@/core/training';
import { recordedPastWeeks } from '@/core/training-log';
import { useLanguage } from '@/state/preferences';
import { useTrainingLog } from '@/state/training';
import { space } from '@/theme';

const COPY = {
  history: bilingual('History', 'Historial'),
  title: bilingual('What already happened', 'Lo que ya pasó'),
  thisWeek: bilingual('This week', 'Esta semana'),
  weekOf: bilingual('Week of', 'Semana del'),
  sessions: bilingual('Sessions', 'Sesiones'),
  inTheWater: bilingual('In the water', 'En el agua'),
  time: bilingual('Time', 'Tiempo'),
  empty: bilingual(
    'Sessions appear here once you have finished them.',
    'Las sesiones aparecen aquí una vez que las terminas.'
  ),
};

/** A record and not a scorecard: volume is a fact, and adherence is a judgement. */
export function HistoryScreen() {
  const language = useLanguage();
  const log = useTrainingLog();
  const recorded = log.currentWeek.sessions
    .filter(isRecorded)
    .sort((a, b) => b.date - a.date);

  return (
    <Screen testID="history">
      <ScreenTitle eyebrow={COPY.history(language)} title={COPY.title(language)} />
      <CoachCard />

      <View style={styles.week}>
        <Text variant="eyebrow" role="heading">
          {COPY.thisWeek(language)}
        </Text>
        <Totals sessions={recorded} />
        {recorded.length === 0 ? (
          <Card subtle style={styles.empty}>
            <Text variant="small">{COPY.empty(language)}</Text>
          </Card>
        ) : (
          recorded.map((session) => <HistoryRow key={session.id} session={session} />)
        )}
      </View>

      {recordedPastWeeks(log).map((week) => (
        <View key={week.id} style={styles.week}>
          <Text variant="eyebrow" role="heading">
            {`${COPY.weekOf(language)} ${formatDate(week.startDate, language, {
              month: 'short',
              day: 'numeric',
            })}`}
          </Text>
          {week.sessions.map((session) => (
            <HistoryRow key={session.id} session={session} />
          ))}
        </View>
      ))}
    </Screen>
  );
}

function Totals({ sessions }: { sessions: Session[] }) {
  const language = useLanguage();
  const done = sessions.filter(({ state }) => state !== 'skipped').length;
  const water = sessions
    .filter(({ discipline }) => discipline === 'pool' || discipline === 'openWater')
    .flatMap((session) => completedDistance(session) ?? [])
    .reduce((sum, distance) => sum + inMeters(distance), 0);
  const time = sessions.reduce((sum, session) => sum + completedDuration(session), 0);

  return (
    <AdaptiveRow align="stretch">
      <Total label={COPY.sessions(language)} value={String(done)} />
      <Total
        label={COPY.inTheWater(language)}
        value={water > 0 ? formatDistance(meters(water)) : '—'}
      />
      <Total label={COPY.time(language)} value={time > 0 ? formatClock(time) : '—'} />
    </AdaptiveRow>
  );
}

function Total({ label, value }: { label: string; value: string }) {
  return (
    <Card subtle accessible style={styles.total}>
      <Text variant="eyebrow" shrinkTo={0.7} style={styles.totalLabel}>
        {label}
      </Text>
      <Text variant="metric" size={20} shrinkTo={0.7}>
        {value}
      </Text>
    </Card>
  );
}

const styles = StyleSheet.create({
  week: { gap: space.xs },
  empty: { padding: space.md },
  // Tight enough that the longest name keeps the size of the others.
  total: { flex: 1, gap: space.xs, paddingHorizontal: 10 },
  totalLabel: { letterSpacing: -0.2 },
});
