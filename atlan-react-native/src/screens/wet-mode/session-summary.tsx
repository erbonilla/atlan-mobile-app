import { StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Button } from '@/components/button';
import { RowGroup } from '@/components/card';
import { FillingScroll } from '@/components/screen';
import { Text } from '@/components/text';
import { sessionTitle } from '@/core/copy';
import { bilingual } from '@/core/localization';
import { formatClock, formatDistance, formatNumber } from '@/core/measures';
import { isComplete, type SessionRunSummary } from '@/core/session-run';
import type { Session } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { colors, fonts, space } from '@/theme';

const COPY = {
  complete: bilingual('Session complete', 'Sesión completa'),
  logged: bilingual('Session logged', 'Sesión registrada'),
  planned: bilingual('planned', 'planificado'),
  time: bilingual('Time', 'Tiempo'),
  efforts: bilingual('Efforts', 'Esfuerzos'),
  of: bilingual('of', 'de'),
  skipped: bilingual('Skipped', 'Omitidos'),
  restsCutShort: bilingual('Rests cut short', 'Descansos acortados'),
  done: bilingual('Done', 'Listo'),
};

type SessionSummaryProps = { session: Session; summary: SessionRunSummary; onDone: () => void };

/**
 * What happened, in the same voice whether or not it matched the plan. No score,
 * no streak, no red, and no congratulations either.
 */
export function SessionSummary({ session, summary, onDone }: SessionSummaryProps) {
  const language = useLanguage();
  const { top, bottom } = useSafeAreaInsets();
  const { distanceCovered, plannedDistance, elapsed, workSkipped, restsSkipped } = summary;
  const complete = isComplete(summary);
  const title = sessionTitle(session, language);

  return (
    <View testID="summary" style={[styles.summary, { paddingTop: top, paddingBottom: bottom }]}>
      <FillingScroll>
        <View style={styles.facts}>
          <View style={styles.headline}>
            <Text variant="eyebrow">{(complete ? COPY.complete : COPY.logged)(language)}</Text>
            <Text role="heading" shrinkTo={0.6} style={styles.distance}>
              {distanceCovered ? formatNumber(distanceCovered.value) : formatClock(elapsed)}
              {distanceCovered && <Text style={styles.unit}>{` ${distanceCovered.unit}`}</Text>}
            </Text>
            <Text variant="small">
              {plannedDistance && !complete
                ? `${title} · ${COPY.planned(language)} ${formatDistance(plannedDistance)}`
                : title}
            </Text>
          </View>
          <RowGroup>
            <Row label={COPY.time(language)} value={formatClock(elapsed)} />
            <Row
              label={COPY.efforts(language)}
              value={`${summary.workCompleted} ${COPY.of(language)} ${summary.workPlanned}`}
            />
            {workSkipped > 0 && (
              <Row label={COPY.skipped(language)} value={String(workSkipped)} />
            )}
            {restsSkipped > 0 && (
              <Row label={COPY.restsCutShort(language)} value={String(restsSkipped)} />
            )}
          </RowGroup>
        </View>
        <Button
          title={COPY.done(language)}
          icon={{ name: 'success', weight: 'bold' }}
          onPress={onDone}
        />
      </FillingScroll>
    </View>
  );
}

function Row({ label, value }: { label: string; value: string }) {
  return (
    <View accessible style={styles.row}>
      <Text variant="eyebrow" style={styles.label}>
        {label}
      </Text>
      <Text variant="metric" size={17}>
        {value}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  summary: { flex: 1, backgroundColor: colors.surfaceDeep },
  facts: { flexGrow: 1, justifyContent: 'center', gap: space.lg },
  headline: { gap: space.xs },
  distance: {
    fontFamily: fonts.headingHeavy,
    fontSize: 72,
    fontVariant: ['tabular-nums'],
  },
  unit: { fontFamily: fonts.headingHeavy, fontSize: 24 },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: space.sm,
    padding: space.sm,
    backgroundColor: colors.surface,
  },
  label: { flex: 1 },
});
