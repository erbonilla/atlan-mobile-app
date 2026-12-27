import { Redirect, useLocalSearchParams } from 'expo-router';

import { SessionScreen } from '@/screens/session-screen';
import { useSession } from '@/state/training';

export default function SessionRoute() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const session = useSession(id);
  // The week can end while this is open, and take the session with it.
  return session ? <SessionScreen session={session} /> : <Redirect href="/" />;
}
