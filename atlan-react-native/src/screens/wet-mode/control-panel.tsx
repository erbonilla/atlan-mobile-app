import { StyleSheet, View } from 'react-native';
import Animated, { FadeIn, FadeOut, useReducedMotion } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Button } from '@/components/button';
import { FillingScroll } from '@/components/screen';
import { Text } from '@/components/text';
import { bilingual } from '@/core/localization';
import { useLanguage } from '@/state/preferences';
import { colors, space } from '@/theme';

const COPY = {
  paused: bilingual('Paused', 'Pausado'),
  resume: bilingual('Resume', 'Reanudar'),
  skipRest: bilingual('Skip rest', 'Saltar descanso'),
  skipStep: bilingual('Skip this step', 'Saltar este paso'),
  previous: bilingual('Previous step', 'Paso anterior'),
  end: bilingual('End session', 'Terminar sesión'),
};

type ControlPanelProps = {
  stepName: string;
  resting: boolean;
  canStepBack: boolean;
  onResume: () => void;
  onSkip: () => void;
  onStepBack: () => void;
  onEnd: () => void;
};

/** Everything a paused athlete can do. They have stopped, so these are taps. */
export function ControlPanel({
  stepName,
  resting,
  canStepBack,
  onResume,
  onSkip,
  onStepBack,
  onEnd,
}: ControlPanelProps) {
  const language = useLanguage();
  const { top, bottom } = useSafeAreaInsets();
  const reduceMotion = useReducedMotion();

  return (
    <Animated.View
      accessibilityViewIsModal
      testID="control-panel"
      entering={reduceMotion ? undefined : FadeIn.duration(200)}
      exiting={reduceMotion ? undefined : FadeOut.duration(200)}
      style={[styles.panel, { paddingTop: top, paddingBottom: bottom }]}>
      <FillingScroll>
        <View style={styles.content}>
          <Text variant="eyebrow" style={styles.centered}>
            {COPY.paused(language)}
          </Text>
          <Text variant="h2" role="heading" style={[styles.centered, styles.step]}>
            {stepName}
          </Text>
          <Button
            title={COPY.resume(language)}
            icon={{ name: 'play', weight: 'bold' }}
            onPress={onResume}
          />
          <Button
            title={(resting ? COPY.skipRest : COPY.skipStep)(language)}
            variant="outline"
            icon={{ name: 'skipForward', weight: 'bold' }}
            onPress={onSkip}
          />
          {/* Wet hands swipe by mistake, so there is a way to undo it. */}
          <Button
            title={COPY.previous(language)}
            variant="ghost"
            icon={{ name: 'skipBack', weight: 'bold' }}
            disabled={!canStepBack}
            onPress={onStepBack}
          />
          <Button
            title={COPY.end(language)}
            variant="ghost"
            icon={{ name: 'close', weight: 'bold' }}
            onPress={onEnd}
          />
        </View>
      </FillingScroll>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  panel: { ...StyleSheet.absoluteFill, backgroundColor: colors.panel },
  content: {
    flexGrow: 1,
    width: '100%',
    maxWidth: 420,
    alignSelf: 'center',
    justifyContent: 'center',
    gap: space.sm,
    padding: space.xs,
  },
  centered: { textAlign: 'center' },
  step: { marginBottom: space.xs },
});
