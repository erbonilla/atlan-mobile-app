import { Redirect } from 'expo-router';

import { SwapScreen } from '@/screens/swap-screen';
import { usePendingSwap } from '@/state/pending-swap';

export default function SwapRoute() {
  const proposal = usePendingSwap();
  return proposal ? <SwapScreen proposal={proposal} /> : <Redirect href="/" />;
}
