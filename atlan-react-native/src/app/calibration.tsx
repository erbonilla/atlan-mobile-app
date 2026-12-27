import { useRouter } from 'expo-router';

import { OnboardingScreen } from '@/screens/onboarding-screen';
import { useLanguage } from '@/state/preferences';

/** The onboarding questions again, opened from Settings. */
export default function CalibrationRoute() {
  const router = useRouter();
  const language = useLanguage();
  return (
    <OnboardingScreen
      startAt="calibration"
      initialLanguage={language}
      onFinish={() => router.back()}
    />
  );
}
