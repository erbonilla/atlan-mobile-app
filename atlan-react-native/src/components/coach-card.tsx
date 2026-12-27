import { StyleSheet, View } from 'react-native';

import { CLUB_PHONE_LABEL, whatsAppUrl } from '@/core/club';
import { bilingual } from '@/core/localization';
import { useLanguage } from '@/state/preferences';
import { colors, space } from '@/theme';
import { Card } from './card';
import { LinkButton } from './link-button';
import { Text } from './text';

const COPY = {
  role: bilingual('Head coach and founder', 'Entrenador principal y fundador'),
  experience: bilingual(
    '25+ years of coaching experience',
    '25+ años de experiencia como entrenador'
  ),
  certifications: [
    bilingual(
      'International certified swimming coach',
      'Entrenador certificado internacional de natación'
    ),
    bilingual('Swimming biomechanics specialist', 'Especialista en biomecánica de natación'),
    bilingual(
      'International Ironman certified coach, triathlon',
      'Entrenador certificado internacional Ironman, triatlón'
    ),
  ],
  message: bilingual('Message us on WhatsApp', 'Escríbenos por WhatsApp'),
  question: bilingual(
    'Hi Atlan, I have a question about my training',
    'Hola Atlan, tengo una consulta sobre mi entrenamiento'
  ),
};

/** The real coach and the one way to reach them, with no promise of a quick reply. */
export function CoachCard() {
  const language = useLanguage();
  return (
    <Card style={styles.card}>
      <Text variant="eyebrow">{COPY.role(language)}</Text>
      <Text variant="h3" style={styles.name}>
        Edgar Bonilla
      </Text>
      <Text variant="small">{COPY.experience(language)}</Text>
      <View style={styles.certifications}>
        {COPY.certifications.map((certification) => (
          <Text key={certification('en')} variant="small" color={colors.text}>
            {certification(language)}
          </Text>
        ))}
      </View>
      <LinkButton
        title={COPY.message(language)}
        variant="secondary"
        url={whatsAppUrl(COPY.question(language))}
      />
      <Text selectable variant="caption">{`WhatsApp ${CLUB_PHONE_LABEL}`}</Text>
    </Card>
  );
}

const styles = StyleSheet.create({
  card: { gap: space.sm },
  name: { textTransform: 'none', letterSpacing: 0 },
  certifications: { gap: space.xs },
});
