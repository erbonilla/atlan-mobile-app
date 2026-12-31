import { useRouter } from 'expo-router';
import { StyleSheet, View } from 'react-native';

import { Button } from '@/components/button';
import { Card } from '@/components/card';
import { DayRow } from '@/components/day-row';
import { Screen, ScreenTitle } from '@/components/screen';
import { Text } from '@/components/text';
import { WeeklyArc } from '@/components/weekly-arc';
import { CLUB_PLANS } from '@/core/club';
import { planFrequency } from '@/core/copy';
import { bilingual, type Language } from '@/core/localization';
import { formatDistance, inMeters, meters, sumDistances } from '@/core/measures';
import { hasBlock, type TrainingWeek } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { useTrainingLog } from '@/state/training';
import { useNow } from '@/state/use-now';
import { space } from '@/theme';

const COPY = {
  plan: bilingual('Plan', 'Plan'),
  weekAsArc: bilingual('The week, as an arc', 'La semana, como un arco'),
  yourWeek: bilingual('Your classes this week', 'Tus clases de esta semana'),
  clubClasses: bilingual('Club classes', 'Clases del club'),
  exampleWeek: bilingual(
    'This week is an example. Choose your plan and class times to see your own.',
    'Esta semana es un ejemplo. Elige tu plan y tus horarios para ver la tuya.'
  ),
  chooseClasses: bilingual('Choose my classes', 'Elegir mis clases'),
  changeClasses: bilingual('Change my classes', 'Cambiar mis clases'),
};

/** The planned volume, as a fact about the week and not a target to be behind on. */
function volumeSummary({ sessions }: TrainingWeek, language: Language): string {
  const count = sessions.filter(({ discipline }) => discipline !== 'rest').length;
  const water = sumDistances(
    sessions
      .filter(({ discipline }) => discipline === 'pool' || discipline === 'openWater')
      .flatMap(({ distance }) => (distance ? meters(inMeters(distance)) : []))
  );
  if (!water) {
    return bilingual(`${count} sessions planned`, `${count} sesiones planificadas`)(language);
  }
  const volume = formatDistance(water);
  return bilingual(
    `${count} sessions · ${volume} in the water`,
    `${count} sesiones · ${volume} en el agua`
  )(language);
}

/**
 * The week as a list of days under an arc. A calendar grid would invite the
 * athlete to audit the empty boxes, so there is none, and no adherence score.
 */
export function PlanScreen() {
  const language = useLanguage();
  const now = useNow();
  const { currentWeek: week } = useTrainingLog();
  const { blockIndex, blockTotal } = week;
  const inBlock = hasBlock(week);
  const block = bilingual(
    `Block ${blockIndex} of ${blockTotal}`,
    `Bloque ${blockIndex} de ${blockTotal}`
  );

  return (
    <Screen testID="plan">
      <ScreenTitle
        eyebrow={COPY.plan(language)}
        title={(inBlock ? COPY.weekAsArc : COPY.yourWeek)(language)}
        detail={inBlock ? block(language) : undefined}
      />
      <ClubClasses />
      {inBlock && (
        <Card style={styles.card}>
          <WeeklyArc week={week} height={100} />
          <Text variant="caption">{volumeSummary(week, language)}</Text>
        </Card>
      )}
      <View style={styles.days}>
        {week.sessions.map((session) => (
          <DayRow key={session.id} session={session} now={now} />
        ))}
      </View>
    </Screen>
  );
}

/** The athlete's plan at the club, or the way to choose one. */
function ClubClasses() {
  const router = useRouter();
  const language = useLanguage();
  const { clubChoice } = useTrainingLog();

  return (
    <Card style={styles.card}>
      <Text variant="eyebrow">{COPY.clubClasses(language)}</Text>
      {clubChoice ? (
        <Text>
          {`${CLUB_PLANS[clubChoice.plan].name} · ${planFrequency(clubChoice.plan, language)}`}
        </Text>
      ) : (
        <Text variant="small">{COPY.exampleWeek(language)}</Text>
      )}
      <Button
        title={(clubChoice ? COPY.changeClasses : COPY.chooseClasses)(language)}
        variant={clubChoice ? 'outline' : 'secondary'}
        onPress={() => router.navigate('/classes')}
      />
    </Card>
  );
}

const styles = StyleSheet.create({
  card: { gap: space.sm },
  days: { gap: space.xs },
});
