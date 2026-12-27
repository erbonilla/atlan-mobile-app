import { OnboardingScreen } from '@/screens/onboarding-screen';
import { setPreferences } from '@/state/preferences';

export default function OnboardingRoute() {
  return (
    <OnboardingScreen onFinish={(language) => setPreferences({ language, onboarded: true })} />
  );
}
