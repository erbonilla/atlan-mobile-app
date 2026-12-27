import { Redirect, useLocalSearchParams } from 'expo-router';

import { WetModeScreen } from '@/screens/wet-mode/wet-mode-screen';
import { useSession } from '@/state/training';

export default function WetModeRoute() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const session = useSession(id);
  return session ? <WetModeScreen session={session} /> : <Redirect href="/" />;
}
