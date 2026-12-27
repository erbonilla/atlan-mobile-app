import { StyleSheet, View } from 'react-native';

import { AdaptiveRow } from '@/components/adaptive-row';
import { Card } from '@/components/card';
import { Wordmark } from '@/components/logo';
import { Screen } from '@/components/screen';
import { SessionCard } from '@/components/session-card';
import { Text } from '@/components/text';
import { WeeklyArc } from '@/components/weekly-arc';
import { WhyButton } from '@/components/why-button';
import { bilingual, formatDate, LONG_DAY, type Bilingual } from '@/core/localization';
import { hasBlock, nextSessionAfter, sessionOn, type TrainingWeek } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { useTrainingLog } from '@/state/training';
import { useNow } from '@/state/use-now';
import { colors, fonts, space } from '@/theme';

const COPY = {
  morning: bilingual('Good morning', 'Buenos días'),
  afternoon: bilingual('Good afternoon', 'Buenas tardes'),
  evening: bilingual('Good evening', 'Buenas noches'),
  today: bilingual('Today', 'Hoy'),
  weeklyArc: bilingual('Weekly arc', 'Arco semanal'),
  loadOnTrack: bilingual('Load on track', 'Carga en curso'),
  noMoreClasses: bilingual(
    'No more classes this week. Your next week starts on its own.',
    'No hay más clases esta semana. La próxima empieza sola.'
  ),
};

/** The hours an athlete would recognise: a 5 AM swim is a morning. */
function greeting(now: number): Bilingual {
  const hour = new Date(now).getHours();
  if (hour >= 4 && hour < 12) return COPY.morning;
  if (hour >= 12 && hour < 18) return COPY.afternoon;
  return COPY.evening;
}

/**
 * The morning glance. It holds six things at most: today's session, its button,
 * the weekly arc and three metrics. Adding a seventh means removing one.
 */
export function HomeScreen() {
  const language = useLanguage();
  const now = useNow();
  const { currentWeek: week } = useTrainingLog();
  const today = sessionOn(week, now);

  return (
    <Screen testID="home">
      <View style={styles.header}>
        <View style={styles.brand}>
          <Wordmark />
          <Text variant="small" style={styles.date}>
            {formatDate(now, language, LONG_DAY)}
          </Text>
        </View>
        <Text variant="h3" role="heading">
          {greeting(now)(language)}
        </Text>
      </View>

      {today && <SessionCard session={today} dayName={COPY.today(language)} />}

      {hasBlock(week) ? (
        <>
          <WeeklyLoad week={week} />
          <Metrics />
        </>
      ) : (
        <NextClass week={week} now={now} isTodayEmpty={!today} />
      )}
    </Screen>
  );
}

/** Takes the place of the arc and metrics, which are still example figures. */
function NextClass({
  week,
  now,
  isTodayEmpty,
}: {
  week: TrainingWeek;
  now: number;
  isTodayEmpty: boolean;
}) {
  const language = useLanguage();
  const next = nextSessionAfter(week, now);
  if (next) {
    return (
      <SessionCard session={next} dayName={formatDate(next.date, language, { weekday: 'long' })} />
    );
  }
  return isTodayEmpty ? <Text variant="small">{COPY.noMoreClasses(language)}</Text> : null;
}

function WeeklyLoad({ week }: { week: TrainingWeek }) {
  const language = useLanguage();
  return (
    <Card style={styles.arc}>
      <View style={styles.arcHeader}>
        <Text variant="eyebrow">{COPY.weeklyArc(language)}</Text>
        <WhyButton
          rationaleKey="why.metric.load"
          topic={COPY.weeklyArc(language)}
          style={styles.arcWhy}
        />
      </View>
      <WeeklyArc week={week} height={120} />
      <Text variant="small">{COPY.loadOnTrack(language)}</Text>
    </Card>
  );
}

/** Example figures, shown only beside the example week. */
const METRICS = [
  {
    key: 'why.metric.load',
    label: bilingual('Load', 'Carga'),
    state: bilingual('On track', 'En curso'),
    detail: bilingual('Week 18/24', 'Semana 18/24'),
  },
  {
    key: 'why.metric.consistency',
    label: bilingual('Consistency', 'Constancia'),
    state: bilingual('72 days', '72 días'),
    detail: bilingual('Sustainable', 'Sostenible'),
  },
  {
    key: 'why.metric.recovery',
    label: bilingual('Recovery', 'Recuperación'),
    state: bilingual('Good', 'Buena'),
    detail: bilingual('Sleep 7h32', 'Sueño 7h32'),
  },
];

function Metrics() {
  const language = useLanguage();
  return (
    <AdaptiveRow align="stretch">
      {METRICS.map(({ key, label, state, detail }) => (
        <Card key={key} subtle style={styles.metric}>
          <WhyButton rationaleKey={key} topic={label(language)} style={styles.metricWhy} />
          <Text variant="eyebrow" shrinkTo={0.7} style={styles.metricLabel}>
            {label(language)}
          </Text>
          <Text variant="small" shrinkTo={0.8} style={styles.metricState}>
            {state(language)}
          </Text>
          <Text variant="caption">{detail(language)}</Text>
        </Card>
      ))}
    </AdaptiveRow>
  );
}

const styles = StyleSheet.create({
  header: { gap: space.xs },
  brand: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    alignItems: 'center',
    justifyContent: 'space-between',
    columnGap: space.sm,
  },
  date: { flexShrink: 1 },
  arc: { gap: space.sm },
  arcHeader: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  // The touch target is wider than its circle. This lines the circle up with the edge.
  arcWhy: { marginVertical: -space.sm, marginRight: -13 },
  // Starts below the button's circle, so that the longest name keeps the size of the others.
  metric: { flex: 1, gap: space.xs, paddingTop: 36, paddingHorizontal: 10 },
  metricWhy: { position: 'absolute', top: -6, right: -6, zIndex: 1 },
  metricLabel: { textTransform: 'none', letterSpacing: 0 },
  metricState: { fontFamily: fonts.bodyBold, color: colors.text },
});
