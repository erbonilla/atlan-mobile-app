/** The whole app, driven the way an athlete would, from what is on the screen. */
import { act, fireEvent, screen, within } from '@testing-library/react-native';
import * as Brightness from 'expo-brightness';
import { renderRouter } from 'expo-router/testing-library';
import * as Notifications from 'expo-notifications';
import { Alert, Linking, type AlertButton } from 'react-native';

import { getPreferences, setPreferences } from '@/state/preferences';
import { chooseClub, getTrainingLog, refreshWeek } from '@/state/training';

const SUNDAY_MORNING = new Date(2026, 11, 27, 9);

const button = (name: string | RegExp) => screen.getByRole('button', { name });
const press = (name: string | RegExp) => fireEvent.press(button(name));
const wait = (seconds: number) => act(() => jest.advanceTimersByTimeAsync(seconds * 1000));

async function openApp(initialUrl = '/') {
  await renderRouter('./src/app', { initialUrl });
  await wait(1);
}

async function openTab(name: string) {
  await fireEvent.press(screen.getByRole('tab', { name }));
  await wait(1);
}

/** The session is also in Plan's list, one tab over. */
async function openTodaysSession() {
  const home = within(screen.getByTestId('home'));
  await fireEvent.press(home.getByText('Threshold · ~30 min'));
}

beforeEach(() => {
  // The log is first made on the real date. Moving out of its week and back gives each test
  // a fresh week on the same Sunday, whatever day the tests are run.
  jest.useFakeTimers({ now: new Date(2100, 0, 1) });
  refreshWeek();
  jest.setSystemTime(SUNDAY_MORNING);
  refreshWeek();
  setPreferences({
    onboarded: true,
    language: 'en',
    useZones: false,
    swimThreshold: 95,
    notifyReminders: false,
  });
  jest.clearAllMocks();
});

test('a first launch asks for a language, then the questions, then shows Home', async () => {
  setPreferences({ onboarded: false });
  await openApp();
  expect(screen.getByText('Choose your language')).toBeOnTheScreen();
  expect(screen.getByText('Elige tu idioma')).toBeOnTheScreen();

  await press('Español');
  await press('Comenzar');
  expect(button('Continuar')).toBeDisabled();
  expect(screen.getByText(/la app no guarda tus respuestas ni cambia con ellas/)).toBeOnTheScreen();
  for (const answer of [
    'La búsqueda de mejorar',
    'Soltar la sesión y seguir',
    'Solo cuando la pida',
    'Antes de cada sesión',
  ]) {
    await fireEvent.press(screen.getByRole('radio', { name: answer }));
  }
  await press('Continuar');
  expect(screen.getByText('Todo listo para empezar')).toBeOnTheScreen();
  // The answers change nothing, so none comes back as if it were a setting.
  expect(screen.queryByText('Antes de cada sesión')).not.toBeOnTheScreen();
  await press('Ver tu primera sesión');
  await wait(1);

  expect(screen.getByText('Buenos días')).toBeOnTheScreen();
  expect(getPreferences()).toMatchObject({ onboarded: true, language: 'es' });
  expect(Notifications.requestPermissionsAsync).not.toHaveBeenCalled();
});

test('a session opens from Home, and its reason opens from there', async () => {
  await openApp();
  await openTodaysSession();
  await wait(1);
  const session = within(screen.getByTestId('session'));
  expect(session.getByText('4 × 100m at threshold')).toBeOnTheScreen();
  expect(session.getByText('1:35 / 100 m')).toBeOnTheScreen();

  await fireEvent.press(session.getByRole('button', { name: /^Why/ }));
  await wait(1);
  expect(screen.getByText(/Maglischo, E. W. \(2003\)/)).toBeOnTheScreen();
});

test("the athlete's own zones change the session's target", async () => {
  await openApp('/settings');
  await fireEvent.press(screen.getByRole('switch', { name: 'Use my pace zones' }));
  await press('Decrease, Swim threshold');
  expect(getPreferences().swimThreshold).toBe(94);

  await openTab('Home');
  await openTodaysSession();
  await wait(1);
  expect(screen.getByText('1:34 / 100 m')).toBeOnTheScreen();
});

test('choosing a language in Settings changes every tab', async () => {
  await openApp('/settings');
  await fireEvent.press(screen.getByRole('radio', { name: 'Español' }));
  expect(screen.getByRole('tab', { name: 'Ajustes' })).toBeOnTheScreen();
  expect(screen.getByText('Cómo se comporta Atlan')).toBeOnTheScreen();
});

test('a session is counted down, stopped early and kept in History', async () => {
  await openApp();
  await press('Start session');
  await wait(1);
  expect(Brightness.setBrightnessAsync).toHaveBeenLastCalledWith(1);

  await press('Start');
  await wait(10);
  expect(screen.getByRole('timer')).toHaveAccessibleName(
    'Warm-up · Threshold, 6:10 remaining, 400 m · target 1:35, Step 1 of 9'
  );
  await press('Add 15 seconds');
  expect(screen.getByRole('timer')).toHaveAccessibleName(/6:25 remaining/);

  await press('Complete');
  await wait(95);
  // The first 100 m ran out by itself, and its rest began.
  expect(screen.getByRole('timer')).toHaveAccessibleName(/^Rest, 0:25 remaining/);
  await press('Skip rest');

  const alert = jest.spyOn(Alert, 'alert').mockImplementation(() => undefined);
  await press('Exit Wet Mode');
  const [title, message, choices] = alert.mock.calls[0];
  expect(title).toBe('Exit Wet Mode?');
  expect(message).toBe('2 of 6 efforts done. What you finished is saved.');
  const save = (choices as AlertButton[]).find(({ text }) => text === 'Save and exit');
  await act(async () => {
    save?.onPress?.();
  });
  await wait(1);

  expect(Brightness.setBrightnessAsync).toHaveBeenLastCalledWith(1);
  await openTab('History');
  const history = within(screen.getByTestId('history'));
  expect(history.getAllByText('500 m')).toHaveLength(2);
  expect(history.getByText('1:45')).toBeOnTheScreen();
});

test('choosing club classes replaces the example week and survives', async () => {
  await openApp('/plan');
  await press('Choose my classes');
  await wait(1);
  await fireEvent.press(screen.getByRole('radio', { name: /^Tiburón/ }));
  expect(button('Save my classes')).toBeDisabled();
  expect(screen.getByText(/^Monday to Friday, ages 12 and up. Saturday, ages 8 and up./)).toBeOnTheScreen();
  await fireEvent.press(screen.getByRole('checkbox', { name: 'Monday, 5:00 p.m.' }));
  await fireEvent.press(screen.getByRole('checkbox', { name: 'Wednesday, 5:00 p.m.' }));
  expect(screen.getByRole('checkbox', { name: 'Friday, 4:00 p.m.' })).toBeDisabled();
  await press('Save my classes');
  await wait(1);

  const plan = within(screen.getByTestId('plan'));
  expect(plan.getByText('Tiburón · 2 sessions a week')).toBeOnTheScreen();
  await fireEvent.press(plan.getAllByRole('button', { name: /Swim class · 5:00 p.m./ })[0]);
  await wait(1);
  // How long a class is appears neither here nor in History.
  const detail = within(screen.getByTestId('session'));
  expect(detail.getByText('Club class')).toBeOnTheScreen();
  expect(detail.queryByText(/\d+ min$/)).not.toBeOnTheScreen();

  const openURL = jest.spyOn(Linking, 'openURL').mockResolvedValue(undefined);
  await fireEvent.press(screen.getByRole('link', { name: 'Message us on WhatsApp' }));
  const message = new URL(openURL.mock.calls[0][0]).searchParams.get('text');
  expect(message).toBe(
    'Hi Atlan, I have a question about my class on Monday, December 28, 5:00 p.m. (APP)'
  );
  // Not offered before the day of the class.
  expect(screen.queryByRole('button', { name: 'Mark as done' })).not.toBeOnTheScreen();

  jest.setSystemTime(new Date(2026, 11, 28, 18, 5));
  await wait(60);
  await press('Mark as done');
  expect(getTrainingLog().currentWeek.sessions[0].state).toBe('completed');
  await openTab('History');
  const history = within(screen.getByTestId('history'));
  expect(history.getByText('Swim class · 5:00 p.m.')).toBeOnTheScreen();
  expect(history.queryByText(/^\d+:\d\d/)).not.toBeOnTheScreen();

  jest.setSystemTime(new Date(2027, 0, 3, 9));
  await act(async () => {
    refreshWeek();
  });
  expect(getTrainingLog().currentWeek.sessions.map(({ state }) => state)).toEqual([
    'planned',
    'planned',
  ]);
});

const monday = { weekday: 1, hour: 17, minute: 0 };
const tuesday = { weekday: 2, hour: 19, minute: 0 };
const reminderSwitch = () => screen.getByRole('switch', { name: 'Session reminders' });

test('reminders are asked for, then set for each class that has started', async () => {
  chooseClub({ plan: 'tiburon', slots: [monday, tuesday] });
  await openApp('/settings');
  expect(Notifications.requestPermissionsAsync).not.toHaveBeenCalled();
  expect(Notifications.scheduleNotificationAsync).not.toHaveBeenCalled();

  await fireEvent.press(reminderSwitch());
  await wait(1);
  expect(reminderSwitch()).toBeChecked();
  // The Tuesday class begins in January.
  expect(jest.mocked(Notifications.scheduleNotificationAsync).mock.calls).toEqual([
    [
      {
        identifier: 'class-reminder-1-17-0',
        content: { title: 'Swim class today', body: '5:00 p.m. at the club.' },
        trigger: expect.objectContaining({ type: 'weekly', weekday: 2, hour: 7, minute: 0 }),
      },
    ],
  ]);
});

test('reminders stay off, and say why, when the phone refuses them', async () => {
  jest
    .mocked(Notifications.requestPermissionsAsync)
    .mockResolvedValueOnce({ granted: false } as Notifications.NotificationPermissionsStatus);
  await openApp('/settings');
  await fireEvent.press(reminderSwitch());
  await wait(1);
  expect(reminderSwitch()).not.toBeChecked();
  expect(screen.getByText(/^Notifications are off for Atlan/)).toBeOnTheScreen();
  expect(Notifications.scheduleNotificationAsync).not.toHaveBeenCalled();
});
