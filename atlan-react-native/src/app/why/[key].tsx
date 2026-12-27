import { useLocalSearchParams } from 'expo-router';

import { WhyScreen } from '@/screens/why-screen';

export default function WhyRoute() {
  const { key } = useLocalSearchParams<{ key: string }>();
  return <WhyScreen rationaleKey={key} />;
}
