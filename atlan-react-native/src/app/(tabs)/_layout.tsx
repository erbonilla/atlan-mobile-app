import { useSegments } from 'expo-router';
import { TopTabs } from 'expo-router/js-top-tabs';

import { TabBar } from '@/components/tab-bar';
import { colors } from '@/theme';

/** Four roots. Tap the bar, or swipe between them. */
export default function TabsLayout() {
  const segments: string[] = useSegments();
  // Inside a session, a sideways swipe belongs to "back" and not to the next tab.
  const isAtRoot = !segments.includes('session');

  return (
    <TopTabs
      tabBarPosition="bottom"
      tabBar={(props) => <TabBar {...props} />}
      screenOptions={{
        swipeEnabled: isAtRoot,
        // A tap goes straight there. Sliding would pass through the tabs in between.
        animationEnabled: false,
        sceneStyle: { backgroundColor: colors.background },
      }}>
      <TopTabs.Screen name="(home)" />
      <TopTabs.Screen name="(plan)" />
      <TopTabs.Screen name="history" />
      <TopTabs.Screen name="settings" />
    </TopTabs>
  );
}
