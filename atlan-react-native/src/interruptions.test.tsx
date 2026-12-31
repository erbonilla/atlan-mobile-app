/** Taps and swipes that arrive while something else is still happening. */
import { act, fireEvent, render, screen, within } from '@testing-library/react-native';
import { router } from 'expo-router';
import { renderRouter } from 'expo-router/testing-library';
import { GestureHandlerRootView, State } from 'react-native-gesture-handler';
import { fireGestureHandler, getByGestureTestId } from 'react-native-gesture-handler/jest-utils';

import { SlideToCommit } from '@/components/slide-to-commit';
import { setPreferences } from '@/state/preferences';
import { refreshWeek } from '@/state/training';

const wait = (seconds: number) => act(() => jest.advanceTimersByTimeAsync(seconds * 1000));
const button = (name: string | RegExp) => screen.getAllByRole('button', { name })[0];

async function open(initialUrl = '/') {
  await renderRouter('./src/app', { initialUrl });
  await wait(1);
}

/** Two taps on the same thing, the second before the first has finished moving the screen. */
async function doubleTap(target: ReturnType<typeof button>) {
  await fireEvent.press(target);
  await fireEvent.press(target);
  await wait(1);
}

async function goBack() {
  await act(async () => router.back());
  await wait(1);
}

beforeEach(() => {
  jest.useFakeTimers({ now: new Date(2100, 0, 1) });
  refreshWeek();
  jest.setSystemTime(new Date(2026, 11, 27, 9));
  refreshWeek();
  setPreferences({ onboarded: true, language: 'en', useZones: false });
});

test.each([
  ['the session', () => within(screen.getByTestId('home')).getByText('Threshold · ~30 min')],
  ['a reason', () => button(/^Why/)],
  ['Wet Mode', () => button('Start session')],
])('a double tap opens %s once', async (_, target) => {
  await open();
  await doubleTap(target());
  expect(screen).not.toHavePathname('/');
  await goBack();
  expect(screen).toHavePathname('/');
});

/** A sweep of `distance` points, then either let go or taken over by the phone. */
async function sweep(gesture: string, distance: Partial<Record<'x' | 'y', number>>, end: State) {
  const { x = 0, y = 0 } = distance;
  await act(async () => {
    fireGestureHandler(getByGestureTestId(gesture), [
      { state: State.BEGAN, translationX: 0, translationY: 0 },
      { state: State.ACTIVE, translationX: 0, translationY: 0 },
      { state: State.ACTIVE, translationX: x, translationY: y },
      { state: end, translationX: x, translationY: y },
    ]);
  });
  await wait(1);
}

test('a swipe counts when it is let go, and not when the phone takes it over', async () => {
  await open();
  await fireEvent.press(button('Start session'));
  await wait(1);
  await fireEvent.press(button('Start'));
  const step = (number: number) => new RegExp(`Step ${number} of 9$`);

  await sweep('swipe-right', { x: 150 }, State.CANCELLED);
  await sweep('pull-down', { y: 300 }, State.CANCELLED);
  expect(screen.getByRole('timer')).toHaveAccessibleName(step(1));
  expect(screen.queryByTestId('control-panel')).not.toBeOnTheScreen();
  await sweep('swipe-right', { x: 60 }, State.END);
  expect(screen.getByRole('timer')).toHaveAccessibleName(step(1));

  await sweep('swipe-right', { x: 150 }, State.END);
  expect(screen.getByRole('timer')).toHaveAccessibleName(step(2));
  await sweep('pull-down', { y: 300 }, State.END);
  expect(screen.getByTestId('control-panel')).toBeOnTheScreen();
});

test('a slide commits once, unless it is moving back when let go', async () => {
  const onCommit = jest.fn();
  await render(
    <GestureHandlerRootView>
      <SlideToCommit label="Slide" onCommit={onCommit} />
    </GestureHandlerRootView>
  );
  const slide = async (velocityX: number, end: State = State.END) => {
    await act(async () => {
      fireGestureHandler(getByGestureTestId('slide'), [
        { state: State.BEGAN, translationX: 0 },
        { state: State.ACTIVE, translationX: 0 },
        { state: State.ACTIVE, translationX: 300 },
        { state: end, translationX: 300, velocityX },
      ]);
    });
    await wait(1);
  };
  await slide(-800);
  await slide(0, State.CANCELLED);
  expect(onCommit).not.toHaveBeenCalled();
  await slide(200);
  await slide(200);
  expect(onCommit).toHaveBeenCalledTimes(1);
});
