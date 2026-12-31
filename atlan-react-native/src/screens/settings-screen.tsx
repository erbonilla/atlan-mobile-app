import Constants from 'expo-constants';
import { useRouter } from 'expo-router';
import { useState } from 'react';
import { Platform, Pressable, StyleSheet, View } from 'react-native';

import { Reveal } from '@/components/reveal';
import { Screen, ScreenTitle } from '@/components/screen';
import {
  ActionRow,
  SettingsNote,
  SettingsSection,
  StepperRow,
  SwitchRow,
  ValueRow,
} from '@/components/settings-rows';
import { Text } from '@/components/text';
import { useLargeText } from '@/components/use-large-text';
import { bilingual, ENDONYMS, LANGUAGES } from '@/core/localization';
import { formatClock } from '@/core/measures';
import { askToRemind } from '@/state/class-reminders';
import { setPreferences, usePreferences } from '@/state/preferences';
import { colors, radius, space, TOUCH_TARGET } from '@/theme';

const COPY = {
  settings: bilingual('Settings', 'Ajustes'),
  title: bilingual('How Atlan behaves', 'Cómo se comporta Atlan'),

  language: bilingual('Language', 'Idioma'),
  languageNote: bilingual(
    "App text follows this choice. Workout content stays as written until that's bilingual too.",
    'El texto de la app sigue esta elección. El contenido de los entrenamientos queda como está escrito hasta que también sea bilingüe.'
  ),

  notifications: bilingual('Notifications', 'Notificaciones'),
  reminders: bilingual('Session reminders', 'Recordatorios de sesión'),
  remindersDetail: bilingual(
    'At 7:00 a.m. on the days of the classes you chose in Plan.',
    'A las 7:00 a.m. los días de las clases que elegiste en Plan.'
  ),
  remindersBlocked: bilingual(
    "Notifications are off for Atlan. Turn them on in the phone's settings, then try again.",
    'Las notificaciones están desactivadas para Atlan. Actívalas en los ajustes del teléfono y prueba de nuevo.'
  ),

  paceZones: bilingual('Pace zones', 'Zonas de ritmo'),
  useZones: bilingual('Use my pace zones', 'Usar mis zonas de ritmo'),
  useZonesDetail: bilingual(
    'Recalculates every target, countdown and rest from your own threshold instead of the pace on the prescription.',
    'Recalcula cada objetivo, cuenta regresiva y descanso desde tu propio umbral en lugar del ritmo de la prescripción.'
  ),
  swimThreshold: bilingual('Swim threshold', 'Umbral de natación'),
  runThreshold: bilingual('Run threshold', 'Umbral de carrera'),
  zonesNote: bilingual(
    'Easy, tempo and VO₂max targets are scaled from these. The scaling is an estimate, not a lab test.',
    'Los objetivos suave, tempo y VO₂max se escalan a partir de esto. Es una estimación, no una prueba de laboratorio.'
  ),

  timing: bilingual('Timing', 'Tiempos'),
  autoAdvance: bilingual(
    'Advance when the clock runs out',
    'Avanzar cuando el reloj llega a cero'
  ),
  autoAdvanceDetail: bilingual(
    'Off, an effort waits for you to say the wall was touched. Rests always advance on their own.',
    'Desactivado, un esfuerzo espera a que confirmes que tocaste la pared. Los descansos siempre avanzan solos.'
  ),
  defaultRest: bilingual('Default rest', 'Descanso predeterminado'),
  defaultRestNote: bilingual(
    'Used between repeats when the session prescribes neither a rest nor a send-off.',
    'Se usa entre repeticiones cuando la sesión no prescribe ni descanso ni salida.'
  ),

  training: bilingual('Training', 'Entrenamiento'),
  units: bilingual('Units', 'Unidades'),
  metric: bilingual('Metric', 'Métrico'),
  unitsNote: bilingual(
    'Endurance sport is metric everywhere. Distances are never region-converted.',
    'El deporte de resistencia es métrico en todas partes. Las distancias nunca se convierten por región.'
  ),
  calibrate: bilingual('See the questions again', 'Ver las preguntas otra vez'),
  calibrateDetail: bilingual(
    'Four questions about how you train. They do not change the app.',
    'Cuatro preguntas sobre tu manera de entrenar. No cambian la app.'
  ),
  calibrateHint: bilingual(
    'Reopens the four questions',
    'Vuelve a abrir las cuatro preguntas'
  ),

  about: bilingual('About', 'Acerca de'),
  version: bilingual('Version', 'Versión'),
  offline: bilingual('Offline', 'Sin conexión'),
  full: bilingual('Full', 'Completo'),
  offlineNote: bilingual(
    'Sessions, targets and history are cached. The app works with the phone in airplane mode.',
    'Las sesiones, objetivos e historial quedan en caché. La app funciona con el teléfono en modo avión.'
  ),
};

const { expoConfig } = Constants;
const BUILD =
  Platform.OS === 'android'
    ? expoConfig?.android?.versionCode
    : expoConfig?.ios?.buildNumber;
const VERSION = `${expoConfig?.version ?? '—'} (${BUILD ?? '—'})`;

/** Nothing here is a productive gesture, so nothing here is Coral. */
export function SettingsScreen() {
  const router = useRouter();
  const preferences = usePreferences();
  const { language } = preferences;
  const [isBlocked, setIsBlocked] = useState(false);

  const changeReminders = async (wanted: boolean) => {
    const allowed = !wanted || (await askToRemind());
    setIsBlocked(!allowed);
    setPreferences({ notifyReminders: wanted && allowed });
  };

  return (
    <Screen testID="settings">
      <ScreenTitle eyebrow={COPY.settings(language)} title={COPY.title(language)} />

      <SettingsSection title={COPY.language(language)}>
        <LanguagePicker />
        <SettingsNote>{COPY.languageNote(language)}</SettingsNote>
      </SettingsSection>

      <SettingsSection title={COPY.notifications(language)}>
        <SwitchRow
          title={COPY.reminders(language)}
          detail={COPY.remindersDetail(language)}
          value={preferences.notifyReminders}
          onChange={changeReminders}
        />
        {isBlocked && <SettingsNote>{COPY.remindersBlocked(language)}</SettingsNote>}
      </SettingsSection>

      <SettingsSection title={COPY.paceZones(language)}>
        <SwitchRow
          title={COPY.useZones(language)}
          detail={COPY.useZonesDetail(language)}
          value={preferences.useZones}
          onChange={(useZones) => setPreferences({ useZones })}
        />
        <Reveal when={preferences.useZones}>
          <StepperRow
            title={COPY.swimThreshold(language)}
            value={preferences.swimThreshold}
            step={1}
            min={45}
            max={240}
            format={(seconds) => `${formatClock(seconds)} /100 m`}
            onChange={(swimThreshold) => setPreferences({ swimThreshold })}
          />
          <StepperRow
            title={COPY.runThreshold(language)}
            value={preferences.runThreshold}
            step={5}
            min={150}
            max={900}
            format={(seconds) => `${formatClock(seconds)} /km`}
            onChange={(runThreshold) => setPreferences({ runThreshold })}
          />
          <SettingsNote>{COPY.zonesNote(language)}</SettingsNote>
        </Reveal>
      </SettingsSection>

      <SettingsSection title={COPY.timing(language)}>
        <SwitchRow
          title={COPY.autoAdvance(language)}
          detail={COPY.autoAdvanceDetail(language)}
          value={preferences.autoAdvanceWork}
          onChange={(autoAdvanceWork) => setPreferences({ autoAdvanceWork })}
        />
        <StepperRow
          title={COPY.defaultRest(language)}
          value={preferences.defaultRest}
          step={5}
          min={0}
          max={300}
          format={(seconds) => `${seconds}s`}
          onChange={(defaultRest) => setPreferences({ defaultRest })}
        />
        <SettingsNote>{COPY.defaultRestNote(language)}</SettingsNote>
      </SettingsSection>

      <SettingsSection title={COPY.training(language)}>
        <ValueRow
          title={COPY.units(language)}
          value={COPY.metric(language)}
          note={COPY.unitsNote(language)}
        />
        <ActionRow
          title={COPY.calibrate(language)}
          detail={COPY.calibrateDetail(language)}
          hint={COPY.calibrateHint(language)}
          onPress={() => router.navigate('/calibration')}
        />
      </SettingsSection>

      <SettingsSection title={COPY.about(language)}>
        <ValueRow title={COPY.version(language)} value={VERSION} />
        <ValueRow
          title={COPY.offline(language)}
          value={COPY.full(language)}
          note={COPY.offlineNote(language)}
        />
      </SettingsSection>
    </Screen>
  );
}

function LanguagePicker() {
  const { language } = usePreferences();
  const isLargeText = useLargeText();
  return (
    <View role="radiogroup" style={[styles.languages, isLargeText && styles.languagesStacked]}>
      {LANGUAGES.map((candidate) => {
        const selected = candidate === language;
        return (
          <Pressable
            key={candidate}
            role="radio"
            aria-checked={selected}
            accessibilityLanguage={candidate}
            onPress={() => setPreferences({ language: candidate })}
            style={({ pressed }) => [
              styles.language,
              !isLargeText && styles.languageShared,
              selected && styles.languageSelected,
              pressed && styles.pressed,
            ]}>
            <Text variant="button" style={styles.languageName}>
              {ENDONYMS[candidate]}
            </Text>
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  languages: {
    flexDirection: 'row',
    gap: space.xs,
    paddingHorizontal: space.sm,
    paddingVertical: space.xs,
  },
  languagesStacked: { flexDirection: 'column' },
  languageShared: { flex: 1 },
  language: {
    minHeight: TOUCH_TARGET,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: radius.md,
    borderCurve: 'continuous',
    borderWidth: 1,
    borderColor: colors.hairlineStrong,
  },
  languageSelected: { backgroundColor: colors.controlOn, borderColor: colors.controlOn },
  pressed: { opacity: 0.6 },
  languageName: { textTransform: 'none' },
});
