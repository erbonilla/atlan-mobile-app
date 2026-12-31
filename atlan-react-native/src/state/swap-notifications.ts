/**
 * Offers a swap as a notification that can be answered from the lock screen.
 * Only the developer screen sends one until there is a real reason to, so the
 * permission is asked for there and never at launch.
 */
import * as Notifications from 'expo-notifications';
import { useRouter } from 'expo-router';
import { useEffect, useEffectEvent } from 'react';
import { Platform } from 'react-native';

import { bilingual, type Language } from '@/core/localization';
import type { SwapProposal } from '@/core/session-swap';
import { setPendingSwap } from './pending-swap';
import { resolveSwap } from './training';

const CATEGORY = 'session-swap';
const CHANNEL = 'session-swap';
const ACCEPT = 'accept';
const SKIP = 'skip';

const COPY = {
  channel: bilingual('Session changes', 'Cambios de sesión'),
  accept: bilingual('Swap it', 'Cambiar'),
  skip: bilingual('Skip today', 'Omitir hoy'),
  body: bilingual(
    "Life happens. Want to swap tomorrow's 6 AM threshold set for a 30-minute easy aerobic on Wednesday? The week still works.",
    'La vida pasa así. ¿Cambiamos el set de umbral de las 6 AM de mañana por 30 minutos aeróbicos suaves el miércoles? La semana sigue funcionando.'
  ),
};

/** Neither answer is marked destructive. Skipping is not a failure, so it is not red. */
async function register(language: Language): Promise<void> {
  const quietly = { opensAppToForeground: false, isDestructive: false };
  await Notifications.setNotificationCategoryAsync(CATEGORY, [
    { identifier: ACCEPT, buttonTitle: COPY.accept(language), options: quietly },
    { identifier: SKIP, buttonTitle: COPY.skip(language), options: quietly },
  ]);
  if (Platform.OS === 'android') {
    await Notifications.setNotificationChannelAsync(CHANNEL, {
      name: COPY.channel(language),
      // eslint-disable-next-line import/namespace -- the rule cannot see this compiled enum
      importance: Notifications.AndroidImportance.HIGH,
    });
  }
}

/** Sends the proposal in `seconds`. Resolves to false when permission is refused. */
export async function scheduleSwapNotification(
  proposal: SwapProposal,
  language: Language,
  seconds: number
): Promise<boolean> {
  await register(language);
  const { granted } = await Notifications.requestPermissionsAsync();
  if (!granted) return false;
  await Notifications.scheduleNotificationAsync({
    content: {
      title: 'Atlan',
      body: COPY.body(language),
      categoryIdentifier: CATEGORY,
      data: { proposal: JSON.stringify(proposal) },
    },
    trigger: {
      type: Notifications.SchedulableTriggerInputTypes.TIME_INTERVAL,
      seconds,
      channelId: CHANNEL,
    },
  });
  return true;
}

/** Applies an answer given on the notification, or opens the sheet to decide there. */
export function useSwapNotificationAnswers(): void {
  const router = useRouter();

  const onResponse = useEffectEvent((response: Notifications.NotificationResponse) => {
    // An answer counts once, and not again at the next launch.
    Notifications.clearLastNotificationResponse();
    const { proposal: text } = response.notification.request.content.data ?? {};
    if (typeof text !== 'string') return;
    const proposal = JSON.parse(text) as SwapProposal;
    if (response.actionIdentifier === ACCEPT) resolveSwap(proposal, 'accepted');
    else if (response.actionIdentifier === SKIP) resolveSwap(proposal, 'skipped');
    else {
      setPendingSwap(proposal);
      router.navigate('/swap');
    }
  });

  useEffect(() => {
    if (Platform.OS === 'web') return;
    // Shown even while the app is open: the day it concerns may be today.
    Notifications.setNotificationHandler({
      handleNotification: async () => ({
        shouldShowBanner: true,
        shouldShowList: true,
        shouldPlaySound: true,
        shouldSetBadge: false,
      }),
    });
    // The answer that started the app came before anything here could listen.
    const first = Notifications.getLastNotificationResponse();
    if (first) onResponse(first);
    const subscription = Notifications.addNotificationResponseReceivedListener((response) =>
      onResponse(response)
    );
    return () => subscription.remove();
  }, []);
}
