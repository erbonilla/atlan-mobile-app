import { useRouter } from 'expo-router';
import { useState } from 'react';
import { ScrollView, StyleSheet, View } from 'react-native';

import { Button } from '@/components/button';
import { Footer } from '@/components/footer';
import { OptionRow } from '@/components/option-row';
import { Reveal } from '@/components/reveal';
import { Text } from '@/components/text';
import {
  CLUB_PLAN_IDS,
  CLUB_PLANS,
  CLUB_WEEKDAYS,
  createClubChoice,
  slotId,
  slotTime,
  TIMETABLE,
  type ClubPlan,
} from '@/core/club';
import { planFrequency, WEEKDAY_NAMES } from '@/core/copy';
import { bilingual } from '@/core/localization';
import type { ClassSlot } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { chooseClub, useTrainingLog } from '@/state/training';
import { colors, COLUMN, space } from '@/theme';

const COPY = {
  title: bilingual('Your plan and class times', 'Tu plan y tus horarios'),
  yourPlan: bilingual('Your plan', 'Tu plan'),
  whoCanJoin: bilingual(
    'Monday to Friday, ages 12 and up. Saturday, ages 8 and up. The coach places you by level.',
    'De lunes a viernes, desde los 12 años. Sábado, desde los 8 años. El coach te ubica según tu nivel.'
  ),
  tuesdayNote: bilingual('From January 2027', 'Desde enero de 2027'),
  save: bilingual('Save my classes', 'Guardar mis clases'),
};

const TUESDAY = 2;

/** A note to oneself and not a booking: no places left, no reserving, no hurry. */
export function ClassPickerScreen() {
  const router = useRouter();
  const language = useLanguage();
  const { clubChoice } = useTrainingLog();
  const [plan, setPlan] = useState(clubChoice?.plan);
  const [slots, setSlots] = useState<ClassSlot[]>(clubChoice?.slots ?? []);
  const choice = plan && createClubChoice(plan, slots);

  const choosePlan = (next: ClubPlan) => {
    // Classes picked for a bigger plan may not fit a smaller one.
    if (slots.length > CLUB_PLANS[next].classesPerWeek) setSlots([]);
    setPlan(next);
  };

  return (
    <View style={styles.screen}>
      <ScrollView testID="classes" contentContainerStyle={styles.page}>
        <Text variant="h2" role="heading">
          {COPY.title(language)}
        </Text>
        <View role="radiogroup" style={styles.group}>
          <Text variant="eyebrow">{COPY.yourPlan(language)}</Text>
          {CLUB_PLAN_IDS.map((id) => (
            <OptionRow
              key={id}
              title={CLUB_PLANS[id].name}
              detail={planFrequency(id, language)}
              selected={id === plan}
              onPress={() => choosePlan(id)}
            />
          ))}
        </View>
        <Reveal when={plan !== undefined}>
          {plan && <Classes plan={plan} slots={slots} onChange={setSlots} />}
        </Reveal>
      </ScrollView>
      <Footer>
        <Button
          title={COPY.save(language)}
          disabled={!choice}
          onPress={() => {
            if (!choice) return;
            chooseClub(choice);
            router.back();
          }}
        />
      </Footer>
    </View>
  );
}

type ClassesProps = {
  plan: ClubPlan;
  slots: ClassSlot[];
  onChange: (slots: ClassSlot[]) => void;
};

function Classes({ plan, slots, onChange }: ClassesProps) {
  const language = useLanguage();
  const limit = CLUB_PLANS[plan].classesPerWeek;
  const pick = bilingual(
    `Pick ${limit} ${limit === 1 ? 'class' : 'classes'} a week`,
    `Elige ${limit} ${limit === 1 ? 'clase' : 'clases'} por semana`
  );

  const isPicked = (slot: ClassSlot) => slots.some((picked) => slotId(picked) === slotId(slot));

  const toggle = (slot: ClassSlot) => {
    if (isPicked(slot)) onChange(slots.filter((picked) => slotId(picked) !== slotId(slot)));
    else if (limit === 1) onChange([slot]);
    else onChange([...slots, slot]);
  };

  return (
    <View style={styles.classes}>
      <View style={styles.group}>
        <Text variant="eyebrow">{pick(language)}</Text>
        <Text variant="small">{COPY.whoCanJoin(language)}</Text>
      </View>
      {CLUB_WEEKDAYS.map((weekday) => {
        const day = WEEKDAY_NAMES[weekday](language);
        return (
          <View key={weekday} style={styles.group}>
            <Text>{day}</Text>
            {weekday === TUESDAY && <Text variant="caption">{COPY.tuesdayNote(language)}</Text>}
            {TIMETABLE.filter((slot) => slot.weekday === weekday).map((slot) => (
              <OptionRow
                key={slotId(slot)}
                role={limit === 1 ? 'radio' : 'checkbox'}
                title={slotTime(slot)}
                accessibilityLabel={`${day}, ${slotTime(slot)}`}
                selected={isPicked(slot)}
                disabled={limit > 1 && slots.length >= limit && !isPicked(slot)}
                onPress={() => toggle(slot)}
              />
            ))}
          </View>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.background },
  page: { ...COLUMN, gap: space.lg, padding: space.md },
  group: { gap: space.xs },
  classes: { gap: space.sm },
});
