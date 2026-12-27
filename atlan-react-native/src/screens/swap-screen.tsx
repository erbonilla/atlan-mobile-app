import { useRouter } from 'expo-router';
import { StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Button } from '@/components/button';
import { Card } from '@/components/card';
import { Icon } from '@/components/icon';
import { FillingScroll } from '@/components/screen';
import { SlideToCommit } from '@/components/slide-to-commit';
import { Text } from '@/components/text';
import { WhyButton } from '@/components/why-button';
import { DISCIPLINE_NAMES, INTENSITY_NAMES } from '@/core/copy';
import { bilingual, type Bilingual } from '@/core/localization';
import { formatDistance } from '@/core/measures';
import type { SwapOutcome, SwapProposal, SwapReason } from '@/core/session-swap';
import type { Session } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { resolveSwap } from '@/state/training';
import { colors, space } from '@/theme';

const COPY = {
  adjusted: bilingual('Session adjusted', 'Sesión ajustada'),
  lifeHappens: bilingual('Life happens.', 'Así es la vida.'),
  swappedFor: bilingual('swapped for', 'cambiada por'),
  weekStillWorks: bilingual('The week still works.', 'La semana sigue funcionando.'),
  slide: bilingual('Slide to swap', 'Desliza para cambiar'),
  skip: bilingual('Skip today', 'Omitir hoy'),
};

const REASONS: Record<SwapReason, Bilingual> = {
  timeConstrained: bilingual(
    "Tomorrow's window got shorter than the session needs.",
    'La ventana de mañana quedó más corta de lo que la sesión necesita.'
  ),
  facilityUnavailable: bilingual(
    "The pool isn't reachable for this one.",
    'La piscina no está disponible para esta.'
  ),
  fatigueSignal: bilingual(
    'Your recent recovery suggests easing this one back.',
    'Tu recuperación reciente sugiere bajarle intensidad a esta.'
  ),
  scheduleCollision: bilingual(
    'This one collides with something already on your week.',
    'Esta choca con algo que ya tienes en tu semana.'
  ),
};

/**
 * The order is fixed: empathy, then the action, then reassurance. Swapping and
 * skipping are both fine outcomes, so nothing here is red.
 */
export function SwapScreen({ proposal }: { proposal: SwapProposal }) {
  const router = useRouter();
  const language = useLanguage();
  const { bottom } = useSafeAreaInsets();

  const answer = (outcome: SwapOutcome) => {
    resolveSwap(proposal, outcome);
    router.back();
  };

  return (
    <View testID="swap" style={[styles.sheet, { paddingBottom: bottom }]}>
      <FillingScroll>
        <View style={styles.header}>
          <Text variant="eyebrow">{COPY.adjusted(language)}</Text>
          <Text variant="h1" role="heading">
            {COPY.lifeHappens(language)}
          </Text>
          <Text variant="small">{REASONS[proposal.reason](language)}</Text>
        </View>

        <Card style={styles.card}>
          <SessionRow session={proposal.original} />
          <View style={styles.swappedFor}>
            <View style={styles.arrow}>
              <Icon name="caretRight" weight="bold" size={14} color={colors.accentSecondary} />
            </View>
            <Text variant="small">{COPY.swappedFor(language)}</Text>
          </View>
          <SessionRow session={proposal.alternative} emphasized />
        </Card>

        <View style={styles.reassurance}>
          <Text>{COPY.weekStillWorks(language)}</Text>
          <WhyButton rationaleKey="why.metric.load" topic={COPY.weekStillWorks(language)} />
        </View>

        <View style={styles.actions}>
          <SlideToCommit label={COPY.slide(language)} onCommit={() => answer('accepted')} />
          <Button
            title={COPY.skip(language)}
            variant="ghost"
            onPress={() => answer('skipped')}
          />
        </View>
      </FillingScroll>
    </View>
  );
}

function SessionRow({ session, emphasized = false }: { session: Session; emphasized?: boolean }) {
  const language = useLanguage();
  const effort = INTENSITY_NAMES[session.intensity](language);
  return (
    <View accessible style={styles.session}>
      <View style={styles.sessionWords}>
        <Text variant="caption" style={styles.discipline}>
          {DISCIPLINE_NAMES[session.discipline](language)}
        </Text>
        <Text color={emphasized ? colors.text : colors.textSecondary}>
          {session.distance ? `${formatDistance(session.distance)} · ${effort}` : effort}
        </Text>
      </View>
      <Text variant="metric" size={14} color={emphasized ? colors.text : colors.textMuted}>
        {`${Math.floor(session.estimatedDuration / 60)} min`}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  sheet: { flex: 1, backgroundColor: colors.background },
  header: { gap: space.xs, paddingTop: space.sm },
  card: { gap: space.sm },
  swappedFor: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: space.xs,
    paddingLeft: space.xs,
  },
  arrow: { transform: [{ rotate: '90deg' }] },
  reassurance: { flexDirection: 'row', flexWrap: 'wrap', alignItems: 'center' },
  actions: { gap: space.md, marginTop: 'auto' },
  session: { flexDirection: 'row', alignItems: 'flex-end', gap: space.xs },
  sessionWords: { flex: 1, gap: 2 },
  discipline: { textTransform: 'uppercase', letterSpacing: 0.8 },
});
