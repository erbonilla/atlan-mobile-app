import { useRouter } from 'expo-router';

import { Button } from '@/components/button';
import { Screen } from '@/components/screen';
import { Text } from '@/components/text';
import { proposeSwap } from '@/core/session-swap';
import { useLanguage } from '@/state/preferences';
import { setPendingSwap } from '@/state/pending-swap';
import { scheduleSwapNotification } from '@/state/swap-notifications';
import { useTrainingLog } from '@/state/training';

/**
 * Development builds only, at atlan://debug. The Session Swapper has no trigger
 * in the app yet, so this is the one way to see it.
 */
export default function DebugRoute() {
  const router = useRouter();
  const language = useLanguage();
  const { currentWeek } = useTrainingLog();
  const planned = currentWeek.sessions.find(({ state }) => state === 'planned');
  const proposal = planned && proposeSwap(planned, 'timeConstrained');
  if (!proposal) return <Text>No planned session to swap.</Text>;

  return (
    <Screen clearsStatusBar={false} testID="debug">
      <Button
        title="Show the swap sheet"
        variant="secondary"
        onPress={() => {
          setPendingSwap(proposal);
          router.push('/swap');
        }}
      />
      <Button
        title="Send the swap notification in 5 s"
        variant="outline"
        onPress={() => {
          scheduleSwapNotification(proposal, language, 5).catch(console.error);
        }}
      />
    </Screen>
  );
}
