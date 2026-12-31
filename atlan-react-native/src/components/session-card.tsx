import { useRouter } from 'expo-router';
import { Pressable, StyleSheet, View } from 'react-native';

import { DISCIPLINE_NAMES, sessionTitle } from '@/core/copy';
import { bilingual } from '@/core/localization';
import { formatDistance } from '@/core/measures';
import type { Session } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { colors, space, TOUCH_TARGET } from '@/theme';
import { Card } from './card';
import { Icon } from './icon';
import { SessionAction } from './session-action';
import { Text } from './text';
import { WhyButton } from './why-button';

const OPENS_SESSION = bilingual('Opens the full session', 'Abre la sesión completa');

type SessionCardProps = {
  session: Session;
  /** "Today", or the weekday when it is a later one. */
  dayName: string;
};

/** The words open the detail; the button starts right away. Two aims, two targets. */
export function SessionCard({ session, dayName }: SessionCardProps) {
  const router = useRouter();
  const language = useLanguage();
  const title = sessionTitle(session, language);

  return (
    <Card style={styles.card}>
      <View style={styles.header}>
        <Text variant="eyebrow" style={styles.eyebrow}>
          {`${dayName} · ${DISCIPLINE_NAMES[session.discipline](language)}`}
        </Text>
        {session.rationaleKey && (
          <WhyButton rationaleKey={session.rationaleKey} topic={title} style={styles.why} />
        )}
      </View>

      {session.discipline === 'rest' ? (
        // Rest is a day, not a link.
        <Text variant="small">{title}</Text>
      ) : (
        <Pressable
          role="button"
          accessibilityHint={OPENS_SESSION(language)}
          onPress={() =>
            router.navigate({ pathname: '/(tabs)/(home)/session/[id]', params: { id: session.id } })
          }
          style={({ pressed }) => [styles.link, pressed && styles.pressed]}>
          {session.distance && (
            <Text variant="metric" size={44} shrinkTo={0.5}>
              {formatDistance(session.distance)}
            </Text>
          )}
          <View style={styles.title}>
            <Text variant="small" style={styles.titleText}>
              {title}
            </Text>
            <Icon name="caretRight" size={12} color={colors.textMuted} />
          </View>
        </Pressable>
      )}

      <SessionAction session={session} />
    </Card>
  );
}

const styles = StyleSheet.create({
  card: { gap: space.sm },
  header: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  eyebrow: { flexShrink: 1 },
  why: { marginVertical: -space.sm, marginRight: -13 },
  link: { minHeight: TOUCH_TARGET, justifyContent: 'center', gap: space.xs },
  pressed: { opacity: 0.6 },
  title: { flexDirection: 'row', alignItems: 'center', gap: 6 },
  titleText: { flexShrink: 1 },
});
