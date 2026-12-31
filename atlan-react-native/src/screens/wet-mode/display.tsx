import { Pressable, StyleSheet, View } from 'react-native';
import { GestureDetector, usePanGesture } from 'react-native-gesture-handler';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { IconButton } from '@/components/icon-button';
import { Text } from '@/components/text';
import { bilingual } from '@/core/localization';
import { formatClock } from '@/core/measures';
import {
  currentStep,
  isAdjustable,
  isResting,
  nextStep,
  remaining,
  totalElapsed,
  type SessionRun,
} from '@/core/session-run';
import type { Intensity } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { colors, radius, space, TOUCH_TARGET, WET_MODE } from '@/theme';
import { Headline } from './headline';
import { headline, stepEffort, stepName } from './step-copy';

const COPY = {
  close: bilingual('Close', 'Cerrar'),
  exit: bilingual('Exit Wet Mode', 'Salir del modo agua'),
  offline: bilingual('Offline · Cached', 'Sin conexión · Guardado'),
  elapsed: bilingual('Elapsed time', 'Tiempo transcurrido'),
  startWhenReady: bilingual("Start when you're ready", 'Empieza cuando quieras'),
  next: bilingual('Next', 'Siguiente'),
  remaining: bilingual('remaining', 'restante'),
  step: bilingual('Step', 'Paso'),
  of: bilingual('of', 'de'),
};

/** Travel before a touch counts as a pull. The gesture measures from there on. */
const ACTIVATION = 60;

type DisplayProps = {
  run: SessionRun;
  now: number;
  intensity: Intensity;
  onExit: () => void;
  onAdjust: (seconds: number) => void;
  /** A long pull down. 200 points is more than a drop of water can manage. */
  onPullDown: () => void;
};

/** The top half: read from arm's length, through wet goggles. */
export function Display({ run, now, intensity, onExit, onAdjust, onPullDown }: DisplayProps) {
  const language = useLanguage();
  const { top } = useSafeAreaInsets();
  const step = currentStep(run);
  const left = remaining(run, now);
  const name = stepName(run, intensity, language);

  const pullDown = usePanGesture({
    testID: 'pull-down',
    minDistance: ACTIVATION,
    runOnJS: true,
    onDeactivate: ({ translationX, translationY, canceled }) => {
      // The phone took the touch, for a call or a notification. Nobody let go.
      if (canceled) return;
      const pulled = translationY + ACTIVATION > WET_MODE.pullDistance;
      if (pulled && Math.abs(translationX) < WET_MODE.swipeDistance) onPullDown();
    },
  });

  const spoken = [
    name,
    left !== undefined && `${formatClock(left)} ${COPY.remaining(language)}`,
    step && stepEffort(step, language),
    `${COPY.step(language)} ${run.index + 1} ${COPY.of(language)} ${run.plan.steps.length}`,
  ];

  return (
    <GestureDetector gesture={pullDown}>
      <View style={[styles.display, { paddingTop: top + space.xs }]}>
        <View style={styles.header}>
          <IconButton
            label={(run.phase === 'ready' ? COPY.close : COPY.exit)(language)}
            icon={{ name: 'caretLeft', weight: 'bold' }}
            size={20}
            onPress={onExit}
          />
          <View style={styles.pill}>
            <View style={styles.dot} />
            <Text variant="caption" color={colors.textSecondary}>
              {COPY.offline(language)}
            </Text>
          </View>
          <Text
            variant="metric"
            color={colors.textMuted}
            accessibilityLabel={`${COPY.elapsed(language)}, ${formatClock(totalElapsed(run, now))}`}
            style={styles.elapsed}>
            {formatClock(totalElapsed(run, now))}
          </Text>
        </View>

        <Track run={run} />

        <View
          accessible
          role="timer"
          accessibilityLabel={spoken.filter(Boolean).join(', ')}
          style={styles.reading}>
          <Text
            variant="small"
            shrinkTo={0.7}
            color={isResting(run) ? colors.accentText : colors.textSecondary}
            style={styles.name}>
            {name}
          </Text>
          <Headline {...headline(run, now)} />
          <Support run={run} />
        </View>

        {/* Always takes its space, so the countdown never jumps. */}
        <View style={styles.adjust}>
          {run.phase !== 'ready' && isAdjustable(run) && (
            <>
              <AdjustButton seconds={-15} onPress={onAdjust} />
              <AdjustButton seconds={15} onPress={onAdjust} />
            </>
          )}
        </View>
      </View>
    </GestureDetector>
  );
}

/** What the clock is for while working, and what comes next while resting. */
function Support({ run }: { run: SessionRun }) {
  const language = useLanguage();
  const step = currentStep(run);
  if (run.phase === 'ready') {
    return <Text color={colors.textSecondary}>{COPY.startWhenReady(language)}</Text>;
  }
  const next = isResting(run) ? nextStep(run) : undefined;
  if (!step) return null;
  return (
    <Text variant="metric" size={20} shrinkTo={0.6} color={colors.textSecondary}>
      {next ? `${COPY.next(language)} · ${stepEffort(next, language)}` : stepEffort(step, language)}
    </Text>
  );
}

/** One mark per step: filled behind, faint ahead. A skipped one is dimmer, never red. */
function Track({ run }: { run: SessionRun }) {
  const markColor = (index: number) => {
    if (index === run.index) return colors.accent;
    if (index > run.index) return colors.trackAhead;
    return run.results[index] === 'completed'
      ? colors.accentSecondary
      : colors.accentSecondaryDim;
  };
  return (
    <View aria-hidden style={styles.track}>
      {run.plan.steps.map((step, index) => (
        <View
          key={index}
          style={[
            styles.mark,
            step.kind === 'rest' && styles.restMark,
            { backgroundColor: markColor(index) },
          ]}
        />
      ))}
    </View>
  );
}

function AdjustButton({
  seconds,
  onPress,
}: {
  seconds: number;
  onPress: (seconds: number) => void;
}) {
  const language = useLanguage();
  const count = Math.abs(seconds);
  const label =
    seconds < 0
      ? bilingual(`Take ${count} seconds off`, `Quitar ${count} segundos`)
      : bilingual(`Add ${count} seconds`, `Añadir ${count} segundos`);
  return (
    <Pressable
      role="button"
      accessibilityLabel={label(language)}
      onPress={() => onPress(seconds)}
      style={({ pressed }) => [styles.adjustButton, pressed && styles.pressed]}>
      <Text variant="metric" color={colors.textSecondary} maxFontSizeMultiplier={1.5}>
        {`${seconds < 0 ? '−' : '+'}${count}s`}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  display: { flex: 1, paddingBottom: space.xs },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingLeft: space.xs,
    paddingRight: space.md,
  },
  pill: {
    flexShrink: 1,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    paddingHorizontal: space.xs,
    paddingVertical: 6,
    borderRadius: radius.full,
    backgroundColor: colors.chip,
  },
  dot: {
    width: 6,
    height: 6,
    borderRadius: radius.full,
    backgroundColor: colors.accentSecondary,
  },
  elapsed: { marginLeft: 'auto', paddingLeft: space.xs },
  track: {
    height: 6,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 3,
    marginTop: space.xs,
    marginHorizontal: space.md,
  },
  mark: { flex: 1, height: 6, borderRadius: radius.full },
  restMark: { height: 3 },
  reading: {
    flex: 1,
    alignItems: 'center',
    paddingTop: 12,
    paddingHorizontal: space.sm,
  },
  name: { textTransform: 'uppercase', letterSpacing: 1.2 },
  adjust: {
    minHeight: TOUCH_TARGET,
    flexDirection: 'row',
    justifyContent: 'center',
    gap: space.sm,
    marginTop: space.xs,
  },
  adjustButton: {
    minWidth: 64,
    minHeight: TOUCH_TARGET,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: radius.full,
    backgroundColor: colors.chip,
  },
  pressed: { opacity: 0.6 },
});
