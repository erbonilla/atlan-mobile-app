import { useEffect, useState } from 'react';
import { BackHandler, ScrollView, StyleSheet, View } from 'react-native';
import Animated, { FadeIn, useReducedMotion } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Button } from '@/components/button';
import { RowGroup } from '@/components/card';
import { Footer } from '@/components/footer';
import { IconButton } from '@/components/icon-button';
import { LogoMark } from '@/components/logo';
import { OptionRow } from '@/components/option-row';
import { FillingScroll } from '@/components/screen';
import { Text } from '@/components/text';
import { ENDONYMS, LANGUAGES, type Language } from '@/core/localization';
import { colors, COLUMN, fonts, precision, radius, space, TOUCH_TARGET } from '@/theme';
import { COPY, LANGUAGE_PROMPTS, QUESTIONS, tunedSettings, type Answers } from './onboarding-copy';

const STEPS = ['language', 'welcome', 'calibration', 'tuned'] as const;
type Step = (typeof STEPS)[number];

type OnboardingScreenProps = {
  /** Set when Settings reopens the questions. Back then stops at that step. */
  startAt?: Step;
  initialLanguage?: Language;
  onFinish: (language: Language) => void;
};

/** Four steps, with no language guessed and no answer already selected. */
export function OnboardingScreen({
  startAt = 'language',
  initialLanguage,
  onFinish,
}: OnboardingScreenProps) {
  const { top, bottom } = useSafeAreaInsets();
  const reduceMotion = useReducedMotion();
  const firstIndex = STEPS.indexOf(startAt);
  const [index, setIndex] = useState(firstIndex);
  const [chosenLanguage, setLanguage] = useState(initialLanguage);
  const [answers, setAnswers] = useState<Answers>({});
  // The first step shows both languages, so this is never seen before a choice.
  const language = chosenLanguage ?? 'en';
  const step = STEPS[index];
  const canGoBack = index > firstIndex;

  const advance = () => setIndex(index + 1);

  useEffect(() => {
    const subscription = BackHandler.addEventListener('hardwareBackPress', () => {
      if (canGoBack) setIndex((current) => current - 1);
      return canGoBack;
    });
    return () => subscription.remove();
  }, [canGoBack]);

  return (
    <View testID={`onboarding-${step}`} style={[styles.screen, { paddingTop: top }]}>
      <View style={styles.progress}>
        {/* The slot stays when there is no way back, so the marks never move. */}
        <View style={styles.backSlot}>
          {canGoBack && (
            <IconButton
              label={COPY.back(language)}
              icon={{ name: 'caretLeft', weight: 'bold' }}
              onPress={() => setIndex(index - 1)}
            />
          )}
        </View>
        <View aria-hidden style={styles.marks}>
          {STEPS.map((name, position) => (
            <Animated.View
              key={name}
              style={[
                styles.mark,
                position <= index && styles.markReached,
                position === index && styles.markCurrent,
                !reduceMotion && { ...precision, transitionProperty: ['width', 'backgroundColor'] },
              ]}
            />
          ))}
        </View>
      </View>

      <Animated.View
        key={step}
        entering={reduceMotion ? undefined : FadeIn.duration(300)}
        style={[styles.step, step !== 'calibration' && { paddingBottom: bottom }]}>
        {step === 'language' && (
          <LanguageStep
            onPick={(picked) => {
              setLanguage(picked);
              advance();
            }}
          />
        )}
        {step === 'welcome' && <WelcomeStep language={language} onBegin={advance} />}
        {step === 'calibration' && (
          <CalibrationStep
            language={language}
            answers={answers}
            onAnswer={(id, option) => setAnswers({ ...answers, [id]: option })}
            onDone={advance}
          />
        )}
        {step === 'tuned' && (
          <TunedStep language={language} answers={answers} onDone={() => onFinish(language)} />
        )}
      </Animated.View>
    </View>
  );
}

function LanguageStep({ onPick }: { onPick: (language: Language) => void }) {
  return (
    <FillingScroll>
      <LogoMark />
      <View style={styles.prompts}>
        {LANGUAGE_PROMPTS.map((prompt, index) => (
          <Text key={prompt} variant="h2" role="heading" accessibilityLanguage={LANGUAGES[index]}>
            {prompt}
          </Text>
        ))}
      </View>
      <View style={styles.languages}>
        {LANGUAGES.map((language) => (
          <Button
            key={language}
            title={ENDONYMS[language]}
            variant="secondary"
            onPress={() => onPick(language)}
          />
        ))}
      </View>
    </FillingScroll>
  );
}

function WelcomeStep({ language, onBegin }: { language: Language; onBegin: () => void }) {
  return (
    <FillingScroll>
      <Text variant="eyebrow" color={colors.accent}>
        {COPY.welcomeEyebrow(language)}
      </Text>
      <Text variant="h1" role="heading">
        {COPY.welcomeTitle(language)}
      </Text>
      <Text style={styles.prose}>{COPY.welcomeBody(language)}</Text>
      <View style={styles.bottom}>
        <Button title={COPY.begin(language)} onPress={onBegin} />
      </View>
    </FillingScroll>
  );
}

type CalibrationStepProps = {
  language: Language;
  answers: Answers;
  onAnswer: (questionId: string, option: number) => void;
  onDone: () => void;
};

function CalibrationStep({ language, answers, onAnswer, onDone }: CalibrationStepProps) {
  return (
    <>
      <ScrollView testID="questions" contentContainerStyle={styles.questions}>
        <View style={styles.titles}>
          <Text variant="h2" role="heading">
            {COPY.calibrationTitle(language)}
          </Text>
          <Text variant="small">{COPY.calibrationDetail(language)}</Text>
        </View>
        {QUESTIONS.map(({ id, prompt, options }) => (
          <View key={id} role="radiogroup" accessibilityLabel={prompt(language)} style={styles.question}>
            <Text>{prompt(language)}</Text>
            {options.map((option, index) => (
              <OptionRow
                key={option('en')}
                title={option(language)}
                selected={answers[id] === index}
                onPress={() => onAnswer(id, index)}
              />
            ))}
          </View>
        ))}
      </ScrollView>
      <Footer>
        <Button
          title={COPY.continue(language)}
          disabled={QUESTIONS.some(({ id }) => answers[id] === undefined)}
          onPress={onDone}
        />
      </Footer>
    </>
  );
}

type TunedStepProps = { language: Language; answers: Answers; onDone: () => void };

function TunedStep({ language, answers, onDone }: TunedStepProps) {
  return (
    <FillingScroll>
      <View style={styles.titles}>
        <Text variant="h2" role="heading">
          {COPY.tunedTitle(language)}
        </Text>
        <Text variant="small">{COPY.tunedDetail(language)}</Text>
      </View>
      <RowGroup>
        {tunedSettings(answers).map(({ label, state, detail }) => (
          <View key={label('en')} accessible style={styles.setting}>
            <View style={styles.settingWords}>
              <Text variant="eyebrow">{label(language)}</Text>
              <Text variant="small">{detail(language)}</Text>
            </View>
            <Text variant="small" color={colors.text} style={styles.settingState}>
              {state(language)}
            </Text>
          </View>
        ))}
      </RowGroup>
      <View style={styles.bottom}>
        <Button
          title={COPY.seeFirstSession(language)}
          icon={{ name: 'caretRight', weight: 'bold' }}
          onPress={onDone}
        />
      </View>
    </FillingScroll>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.background },
  progress: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: space.sm,
    paddingTop: space.sm,
    paddingHorizontal: space.md,
  },
  backSlot: { width: TOUCH_TARGET, height: TOUCH_TARGET },
  marks: { flexDirection: 'row', gap: 6 },
  mark: {
    width: 6,
    height: 3,
    borderRadius: radius.full,
    backgroundColor: colors.hairlineStrong,
  },
  markReached: { backgroundColor: colors.accentSecondary },
  markCurrent: { width: 20 },
  step: { flex: 1 },
  prompts: { gap: space.xs, marginTop: space.xs },
  languages: { gap: space.sm, marginTop: space.xs },
  prose: { lineHeight: 23 },
  bottom: { marginTop: 'auto', paddingTop: space.md },
  questions: { ...COLUMN, gap: space.lg, padding: space.md },
  titles: { gap: space.xs },
  question: { gap: space.xs },
  setting: {
    flexDirection: 'row',
    gap: space.sm,
    padding: space.sm,
    backgroundColor: colors.surface,
  },
  settingWords: { flex: 1, gap: 2 },
  settingState: { fontFamily: fonts.bodyBold },
});
