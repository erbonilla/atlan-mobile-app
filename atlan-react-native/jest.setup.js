/* eslint-env jest */
// On a phone, localStorage is kept in SQLite, which does not run in Node.
jest.mock('expo-sqlite/localStorage/install', () => {
  const saved = new Map();
  global.localStorage = {
    getItem: (key) => saved.get(key) ?? null,
    setItem: (key, text) => saved.set(key, text),
    removeItem: (key) => saved.delete(key),
    clear: () => saved.clear(),
    keys: () => [...saved.keys()],
  };
});

// Hardware the app talks to, and that a test can check it asked for.
jest.mock('expo-notifications', () => ({
  AndroidImportance: { HIGH: 6 },
  SchedulableTriggerInputTypes: { TIME_INTERVAL: 'timeInterval' },
  addNotificationResponseReceivedListener: jest.fn(() => ({ remove: jest.fn() })),
  clearLastNotificationResponse: jest.fn(),
  getLastNotificationResponse: jest.fn(() => null),
  requestPermissionsAsync: jest.fn(async () => ({ granted: true })),
  scheduleNotificationAsync: jest.fn(async () => 'id'),
  setNotificationCategoryAsync: jest.fn(async () => undefined),
  setNotificationChannelAsync: jest.fn(async () => undefined),
  setNotificationHandler: jest.fn(),
}));
jest.mock('expo-brightness', () => ({
  isAvailableAsync: jest.fn(async () => true),
  getBrightnessAsync: jest.fn(async () => 0.4),
  setBrightnessAsync: jest.fn(async () => undefined),
  restoreSystemBrightnessAsync: jest.fn(async () => undefined),
}));
jest.mock('expo-haptics', () => ({
  ImpactFeedbackStyle: { Heavy: 'heavy', Medium: 'medium' },
  impactAsync: jest.fn(async () => undefined),
}));
jest.mock('expo-keep-awake', () => ({ useKeepAwake: jest.fn() }));
