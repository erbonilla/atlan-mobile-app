import { StyleSheet, View } from 'react-native';

import { AdaptiveRow } from '@/components/adaptive-row';
import { Card, RowGroup } from '@/components/card';
import { ClassDetails } from '@/components/class-details';
import { Screen } from '@/components/screen';
import { SessionAction } from '@/components/session-action';
import { Text } from '@/components/text';
import { useLargeText } from '@/components/use-large-text';
import { WhyButton } from '@/components/why-button';
import { BLOCK_NAMES, DISCIPLINE_NAMES, INTENSITY_NAMES } from '@/core/copy';
import { bilingual, formatDate, LONG_DAY } from '@/core/localization';
import { formatClock, formatDistance, formatPace } from '@/core/measures';
import { effectivePace } from '@/core/session-plan';
import type { Session } from '@/core/training';
import { useLanguage, usePreferences, zonesFrom } from '@/state/preferences';
import { colors, space } from '@/theme';

const COPY = {
  clubClass: bilingual('Club class', 'Clase del club'),
  targetPace: bilingual('Target pace', 'Ritmo objetivo'),
  sendOff: bilingual('Send-off', 'Salida'),
};

export function SessionScreen({ session }: { session: Session }) {
  return (
    <Screen clearsStatusBar={false} testID="session">
      <Header session={session} />
      {session.clubClass ? (
        <ClassDetails slot={session.clubClass} date={session.date} />
      ) : (
        <>
          <Blocks session={session} />
          <Targets session={session} />
        </>
      )}
      <SessionAction session={session} />
    </Screen>
  );
}

function Header({ session }: { session: Session }) {
  const language = useLanguage();
  const isStacked = useLargeText();
  const duration = `~${Math.floor(session.estimatedDuration / 60)} min`;
  const effort = session.clubClass
    ? COPY.clubClass(language)
    : INTENSITY_NAMES[session.intensity](language);

  return (
    <View style={styles.header}>
      <Text variant="eyebrow">{formatDate(session.date, language, LONG_DAY)}</Text>
      {/* A class shows when it starts, in its details, and not how long it is. */}
      {!session.clubClass && (
        <AdaptiveRow align="baseline">
          {session.distance && (
            <Text variant="metric" size={40} shrinkTo={0.5} role="heading">
              {formatDistance(session.distance)}
            </Text>
          )}
          <Text variant="small">
            {session.distance && !isStacked ? `· ${duration}` : duration}
          </Text>
        </AdaptiveRow>
      )}
      <View style={styles.effort}>
        <Text color={colors.textSecondary}>
          {DISCIPLINE_NAMES[session.discipline](language)}
        </Text>
        <Text color={colors.textMuted}>·</Text>
        <Text>{effort}</Text>
        {session.rationaleKey && (
          <WhyButton rationaleKey={session.rationaleKey} topic={effort} style={styles.why} />
        )}
      </View>
    </View>
  );
}

function Blocks({ session }: { session: Session }) {
  const language = useLanguage();
  return (
    <RowGroup>
      {session.blocks.map((block) => (
        <View key={block.id} accessible style={styles.block}>
          <View style={styles.blockWords}>
            <Text variant="eyebrow">{BLOCK_NAMES[block.kind](language)}</Text>
            <Text>{block.detail}</Text>
          </View>
          {block.distance && (
            <Text variant="metric" size={13} color={colors.textMuted}>
              {formatDistance(block.distance)}
            </Text>
          )}
        </View>
      ))}
    </RowGroup>
  );
}

/** Shows the pace Wet Mode will use, which is the athlete's own if they chose that. */
function Targets({ session }: { session: Session }) {
  const language = useLanguage();
  const pace = effectivePace(session, zonesFrom(usePreferences()));
  if (!pace && session.sendOff === undefined) return null;
  return (
    <AdaptiveRow gap={space.sm} align="stretch">
      {pace && (
        <Target
          label={COPY.targetPace(language)}
          value={`${formatPace(pace)} / ${formatDistance(pace.per)}`}
        />
      )}
      {session.sendOff !== undefined && (
        <Target label={COPY.sendOff(language)} value={formatClock(session.sendOff)} />
      )}
    </AdaptiveRow>
  );
}

function Target({ label, value }: { label: string; value: string }) {
  return (
    <Card subtle accessible style={styles.target}>
      <Text variant="eyebrow" shrinkTo={0.8}>
        {label}
      </Text>
      <Text variant="metric" size={20} shrinkTo={0.7}>
        {value}
      </Text>
    </Card>
  );
}

const styles = StyleSheet.create({
  header: { gap: space.xs },
  effort: { flexDirection: 'row', flexWrap: 'wrap', alignItems: 'center', columnGap: 6 },
  why: { marginVertical: -12, marginLeft: -10 },
  block: {
    flexDirection: 'row',
    gap: space.sm,
    padding: space.sm,
    backgroundColor: colors.surface,
  },
  blockWords: { flex: 1, gap: 2 },
  target: { flex: 1, gap: space.xs },
});
