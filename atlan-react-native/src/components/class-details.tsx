import { StyleSheet, View } from 'react-native';

import { CLUB_DIRECTIONS_URL, slotTime, whatsAppUrl } from '@/core/club';
import { bilingual, formatDate } from '@/core/localization';
import type { ClassSlot } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { colors, space } from '@/theme';
import { RowGroup } from './card';
import { LinkButton } from './link-button';
import { Text } from './text';

const COPY = {
  time: bilingual('Time', 'Hora'),
  arrive: bilingual('Arrive 10 minutes early.', 'Llega 10 minutos antes.'),
  pool: bilingual('Pool', 'Piscina'),
  poolName: bilingual('APAMAR pool, Zarcero', 'Piscina APAMAR, Zarcero'),
  bring: bilingual('Bring', 'Trae'),
  kit: bilingual('Swim cap, swimsuit and goggles', 'Gorra de natación, traje de baño y gafas'),
  directions: bilingual('Directions', 'Cómo llegar'),
  message: bilingual('Message us on WhatsApp', 'Escríbenos por WhatsApp'),
  question: bilingual(
    'Hi Atlan, I have a question about my class on',
    'Hola Atlan, tengo una consulta sobre mi clase del'
  ),
};

/** In Spanish in both languages: it is what the signs and a taxi driver use. */
const ADDRESS = '500 m oeste del Parque de Zarcero';

/** When, where, and what to bring. The coach sets the workout at the pool. */
export function ClassDetails({ slot, date }: { slot: ClassSlot; date: number }) {
  const language = useLanguage();
  const day = formatDate(date, language, { weekday: 'long', day: 'numeric', month: 'long' });

  return (
    <View style={styles.details}>
      <RowGroup>
        <Row label={COPY.time(language)} value={slotTime(slot)} note={COPY.arrive(language)} />
        <Row label={COPY.pool(language)} value={COPY.poolName(language)} note={ADDRESS} />
        <Row label={COPY.bring(language)} value={COPY.kit(language)} />
      </RowGroup>
      <LinkButton
        title={COPY.directions(language)}
        variant="outline"
        url={CLUB_DIRECTIONS_URL}
      />
      <LinkButton
        title={COPY.message(language)}
        variant="ghost"
        url={whatsAppUrl(`${COPY.question(language)} ${day}, ${slotTime(slot)}`)}
      />
    </View>
  );
}

function Row({ label, value, note }: { label: string; value: string; note?: string }) {
  return (
    <View accessible style={styles.row}>
      <Text variant="eyebrow">{label}</Text>
      <Text>{value}</Text>
      {note && <Text variant="small">{note}</Text>}
    </View>
  );
}

const styles = StyleSheet.create({
  details: { gap: space.md },
  row: { gap: 2, padding: space.sm, backgroundColor: colors.surface },
});
