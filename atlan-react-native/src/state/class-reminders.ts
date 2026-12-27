/** A weekly reminder on the morning of each chosen class, set on the phone itself. */
import * as Notifications from 'expo-notifications';
import { useEffect } from 'react';
import { Platform } from 'react-native';

import { slotId, slotTime, TUESDAY, TUESDAY_START } from '@/core/club';
import { bilingual, type Language } from '@/core/localization';
import type { ClassSlot } from '@/core/training';
import { usePreferences } from './preferences';
import { useTrainingLog } from './training';

const CHANNEL = 'class-reminders';
const ID_PREFIX = 'class-reminder-';

/** Before the first class of any day, which is at 8:30. */
const REMINDER_HOUR = 7;

const COPY = {
  channel: bilingual('Class reminders', 'Recordatorios de clase'),
  title: bilingual('Swim class today', 'Clase de natación hoy'),
  body: (slot: ClassSlot) =>
    bilingual(`${slotTime(slot)} at the club.`, `${slotTime(slot)} en el club.`),
};

/** Resolves to whether reminders may be shown. */
export async function askToRemind(): Promise<boolean> {
  if (Platform.OS === 'web') return true;
  const { granted } = await Notifications.requestPermissionsAsync();
  return granted;
}

async function replaceReminders(slots: ClassSlot[], language: Language): Promise<void> {
  const scheduled = await Notifications.getAllScheduledNotificationsAsync();
  const old = scheduled.filter(({ identifier }) => identifier.startsWith(ID_PREFIX));
  await Promise.all(
    old.map(({ identifier }) => Notifications.cancelScheduledNotificationAsync(identifier))
  );
  if (slots.length === 0) return;

  if (Platform.OS === 'android') {
    await Notifications.setNotificationChannelAsync(CHANNEL, {
      name: COPY.channel(language),
      // eslint-disable-next-line import/namespace -- the rule cannot see this compiled enum
      importance: Notifications.AndroidImportance.DEFAULT,
    });
  }
  await Promise.all(
    slots.map((slot) =>
      Notifications.scheduleNotificationAsync({
        identifier: ID_PREFIX + slotId(slot),
        content: { title: COPY.title(language), body: COPY.body(slot)(language) },
        trigger: {
          type: Notifications.SchedulableTriggerInputTypes.WEEKLY,
          // Counts from Sunday as 1.
          weekday: slot.weekday + 1,
          hour: REMINDER_HOUR,
          minute: 0,
          channelId: CHANNEL,
        },
      })
    )
  );
}

/** Changes run one after another, so an older one never undoes a newer one. */
let lastChange = Promise.resolve();

/** Keeps the phone's reminders in step with the switch, the classes and the language. */
export function useClassReminders(): void {
  const { notifyReminders, language } = usePreferences();
  const { clubChoice } = useTrainingLog();

  useEffect(() => {
    if (Platform.OS === 'web') return;
    const slots = notifyReminders ? (clubChoice?.slots ?? []) : [];
    const running = slots.filter(
      ({ weekday }) => weekday !== TUESDAY || Date.now() >= TUESDAY_START
    );
    lastChange = lastChange
      .then(() => replaceReminders(running, language))
      .catch((error) => console.error('Class reminders could not be set', error));
  }, [notifyReminders, language, clubChoice]);
}
