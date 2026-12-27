import { useKeepAwake } from 'expo-keep-awake';
import { useRouter } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import { useEffect, useEffectEvent, useState } from 'react';
import { Alert, BackHandler, StyleSheet, View } from 'react-native';

import { bilingual } from '@/core/localization';
import {
  adjust,
  complete,
  finish,
  isResting,
  pause,
  resume,
  skip,
  start,
  stepBack,
  summarize,
  togglePause,
  type SessionRun,
} from '@/core/session-run';
import type { Session } from '@/core/training';
import { planOptionsFrom, useLanguage, usePreferences } from '@/state/preferences';
import { recordSummary } from '@/state/training';
import { colors } from '@/theme';
import { ControlPanel } from './control-panel';
import { Display } from './display';
import { SessionSummary } from './session-summary';
import { stepName } from './step-copy';
import { SwipeZone } from './swipe-zone';
import { useFullBrightness } from './use-full-brightness';
import { useSessionRun } from './use-session-run';

const COPY = {
  start: bilingual('Start', 'Empezar'),
  pause: bilingual('Pause', 'Pausar'),
  resume: bilingual('Resume', 'Reanudar'),
  complete: bilingual('Complete', 'Completar'),
  skipRest: bilingual('Skip rest', 'Saltar descanso'),
  exitTitle: bilingual('Exit Wet Mode?', '¿Salir del modo agua?'),
  keepGoing: bilingual('Keep going', 'Seguir'),
  saveAndExit: bilingual('Save and exit', 'Guardar y salir'),
};

/** A rest that is cut short was skipped. An effort was done. */
const moveOn = (run: SessionRun, now: number): SessionRun =>
  isResting(run) ? skip(run, now) : complete(run, now);

/**
 * The session as it happens, for wet hands in full sun. The bottom half is two
 * zones and never more: left pauses, right moves on. Everything else is behind
 * a pause, so no single touch can end a session.
 */
export function WetModeScreen({ session }: { session: Session }) {
  const router = useRouter();
  const language = useLanguage();
  const preferences = usePreferences();
  const [showsPanel, setShowsPanel] = useState(false);
  const { run, now, apply } = useSessionRun(session, planOptionsFrom(preferences), (summary) =>
    recordSummary(session.id, summary)
  );
  useKeepAwake();
  useFullBrightness();

  /** Nothing is lost before the start. After it, the way out pauses and asks. */
  const requestExit = () => {
    if (run.phase === 'ready' || run.phase === 'finished') {
      router.back();
      return;
    }
    apply(pause);
    const { workCompleted, workPlanned } = summarize(run, now);
    const saved = bilingual(
      `${workCompleted} of ${workPlanned} efforts done. What you finished is saved.`,
      `${workCompleted} de ${workPlanned} esfuerzos hechos. Lo que terminaste queda guardado.`
    );
    Alert.alert(
      COPY.exitTitle(language),
      saved(language),
      [
        {
          text: COPY.saveAndExit(language),
          onPress: () => {
            apply(finish);
            router.back();
          },
        },
        { text: COPY.keepGoing(language), isPreferred: true, onPress: () => apply(resume) },
      ],
      { cancelable: true }
    );
  };

  const onHardwareBack = useEffectEvent(() => {
    if (showsPanel) setShowsPanel(false);
    else requestExit();
    return true;
  });
  useEffect(() => {
    const subscription = BackHandler.addEventListener('hardwareBackPress', () => onHardwareBack());
    return () => subscription.remove();
  }, []);

  if (run.phase === 'finished') {
    return (
      <SessionSummary
        session={session}
        summary={summarize(run, now)}
        onDone={() => router.back()}
      />
    );
  }

  const resting = isResting(run);
  const paused = run.phase === 'paused';

  return (
    <View testID="wet-mode" style={styles.screen}>
      <StatusBar hidden />
      <Display
        run={run}
        now={now}
        intensity={session.intensity}
        onExit={requestExit}
        onAdjust={(seconds) => apply((current) => adjust(current, seconds), 'medium')}
        onPullDown={() => {
          if (run.phase === 'ready') return;
          apply(pause, 'medium');
          setShowsPanel(true);
        }}
      />

      <View style={styles.zones}>
        {run.phase === 'ready' ? (
          // One zone, because there is nothing to pause yet.
          <SwipeZone
            key="start"
            label={COPY.start(language)}
            icon={{ name: 'play', weight: 'fill' }}
            direction="right"
            accented
            onCommit={() => apply(start, 'heavy')}
          />
        ) : (
          <>
            <SwipeZone
              key="pause"
              label={(paused ? COPY.resume : COPY.pause)(language)}
              icon={paused ? { name: 'play', weight: 'fill' } : { name: 'pause', weight: 'bold' }}
              direction="left"
              onCommit={() => apply(togglePause, 'medium')}
            />
            <View style={styles.divider} />
            <SwipeZone
              key="advance"
              label={(resting ? COPY.skipRest : COPY.complete)(language)}
              icon={{ name: resting ? 'skipForward' : 'success', weight: 'fill' }}
              direction="right"
              accented
              filled
              onCommit={() => apply(moveOn, 'heavy')}
            />
          </>
        )}
      </View>

      {showsPanel && (
        <ControlPanel
          stepName={stepName(run, session.intensity, language)}
          resting={resting}
          canStepBack={run.index > 0}
          onResume={() => {
            setShowsPanel(false);
            apply(resume, 'heavy');
          }}
          onSkip={() => {
            setShowsPanel(false);
            apply((current, time) => resume(skip(current, time), time), 'medium');
          }}
          onStepBack={() => apply(stepBack, 'medium')}
          onEnd={() => {
            setShowsPanel(false);
            apply(finish, 'heavy');
          }}
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.surfaceDeep },
  zones: { flex: 1, flexDirection: 'row' },
  divider: { width: 1, backgroundColor: colors.hairline },
});
