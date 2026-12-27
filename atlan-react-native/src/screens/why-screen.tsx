import { useRouter } from 'expo-router';
import { ScrollView, StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { IconButton } from '@/components/icon-button';
import { Text } from '@/components/text';
import { bilingual } from '@/core/localization';
import { findWhyEntry, formatCitation, type WhyEntry } from '@/core/why-content';
import { useLanguage } from '@/state/preferences';
import { colors, COLUMN, fonts, radius, space } from '@/theme';

const COPY = {
  close: bilingual('Close', 'Cerrar'),
  mechanism: bilingual('Mechanism', 'Mecanismo'),
  reference: bilingual('Reference', 'Referencia'),
  depth: bilingual('Depth', 'Detalle'),
  missingTitle: bilingual('Explanation not yet written', 'Explicación aún no escrita'),
  missingBody: bilingual(
    'This prescription has no sourced explanation yet. Every “why” carries a source, or the “why” doesn’t ship.',
    'Esta prescripción todavía no tiene una explicación con fuente. Todo “porqué” lleva una fuente, o el “porqué” no sale.'
  ),
};

/** Mechanism first, then the prescription, then the source. No cheering. */
export function WhyScreen({ rationaleKey }: { rationaleKey: string }) {
  const router = useRouter();
  const language = useLanguage();
  const { bottom } = useSafeAreaInsets();
  const entry = findWhyEntry(rationaleKey);

  return (
    <ScrollView
      testID="why"
      style={styles.sheet}
      contentContainerStyle={[styles.page, { paddingBottom: bottom + space.md }]}>
      <View style={styles.header}>
        <Text variant="eyebrow" style={styles.eyebrow}>
          {entry?.eyebrow ?? COPY.depth(language)}
        </Text>
        <IconButton
          label={COPY.close(language)}
          icon={{ name: 'close', weight: 'bold' }}
          onPress={() => router.back()}
        />
      </View>
      {entry ? <Explanation entry={entry} /> : <Missing rationaleKey={rationaleKey} />}
    </ScrollView>
  );
}

/** Stays in the language it was written in, like a coach's workout. */
function Explanation({ entry }: { entry: WhyEntry }) {
  const language = useLanguage();
  return (
    <>
      <Text variant="h2" role="heading">
        {entry.title}
      </Text>
      <Text style={styles.prose}>{entry.mechanism}</Text>
      <View style={styles.bullets}>
        <Text variant="eyebrow">{COPY.mechanism(language)}</Text>
        {entry.bullets.map((bullet) => (
          <View key={bullet} style={styles.bullet}>
            <View style={styles.dot} />
            <Text style={[styles.prose, styles.bulletText]}>{bullet}</Text>
          </View>
        ))}
      </View>
      <Text style={styles.prose}>{entry.prescription}</Text>
      <View style={styles.citation}>
        <Text variant="eyebrow">{COPY.reference(language)}</Text>
        <Text variant="small" style={styles.source}>
          {formatCitation(entry.citation)}
        </Text>
      </View>
    </>
  );
}

/** Says plainly that the source is missing instead of showing an empty sheet. */
function Missing({ rationaleKey }: { rationaleKey: string }) {
  const language = useLanguage();
  return (
    <>
      <Text variant="h3" role="heading">
        {COPY.missingTitle(language)}
      </Text>
      <Text variant="small">{COPY.missingBody(language)}</Text>
      <Text variant="metric" size={12} color={colors.textMuted}>
        {rationaleKey}
      </Text>
    </>
  );
}

const styles = StyleSheet.create({
  sheet: { flex: 1, backgroundColor: colors.background },
  page: { ...COLUMN, gap: space.md, padding: space.md },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    marginBottom: -space.sm,
  },
  eyebrow: { flexShrink: 1 },
  prose: { lineHeight: 23 },
  bullets: { gap: space.xs },
  bullet: { flexDirection: 'row', gap: space.xs },
  bulletText: { flex: 1 },
  dot: {
    width: 4,
    height: 4,
    marginTop: 10,
    borderRadius: radius.full,
    backgroundColor: colors.accentSecondary,
  },
  citation: {
    gap: space.xs,
    padding: space.sm,
    borderRadius: radius.md,
    borderCurve: 'continuous',
    backgroundColor: colors.selected,
  },
  source: { fontFamily: fonts.bodyItalic },
});
