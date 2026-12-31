# Atlan mobile design

What this app commits to on a phone. [`../DESIGN.md`](../DESIGN.md) leads on brand, and
`src/theme` holds the values. Read this before changing a screen, and update it when a
commitment changes.

## App read

A training companion for adults who swim or race around a full life. Calm, minimal, dark
by design. iOS and Android are both first-class; the web build is only for development.
One brand look on both platforms, with each platform's own sheets, alerts, switches and
back gestures underneath.

- Expression 8 of 10: brand type, colour and tab bar.
- Motion 2 of 10: presses, selections and step changes. All of it stops with Reduce Motion.
- Density 4 of 10, and 1 in Wet Mode.

## Navigation

```
tabs (4): Home · Plan · History · Settings
src/app/
  onboarding                 replaces the app until it is finished
  (tabs)/
    (home)/                  → push session/[id], under the tab bar
    (plan)/plan              → push session/[id], under the tab bar
    history
    settings
  classes                    modal, with Close
  why/[key]                  sheet, half height, then full
  swap                       sheet
  calibration                full screen
  wet-mode/[id]              full screen, no swipe to dismiss
  debug                      development builds only
```

- Every main screen is at most two taps from launch.
- Tapping the current tab goes back to its first screen, and then to the top.
- Android back does what the on-screen way back does. In Wet Mode it closes the pause
  panel first, and asks before leaving a running session. In onboarding it returns to the
  question before.
- Tabs also change with a sideways swipe, except inside a session. A tap changes them at
  once, with no slide.
- Opening a screen uses `router.navigate` and not `push`, so a double tap opens it once.

## Look

- Coral marks the one action that moves training forward. One per screen, and none in
  Settings.
- Teal is for structure. Words in teal use `accentText`, which passes contrast.
- Two corner sizes: 8 for buttons and options, 16 for cards.
- Nothing tappable is under 48 points.
- Text follows the phone's text size with no ceiling, except on the tab bar and step
  buttons. Rows stack from 1.5 times upward.
- Content stops growing at 640 points wide. Wet Mode alone fills the screen.

## Motion and touch

- The values are in `src/theme/motion.ts`. Nothing bounces, and nothing shrinks when pressed.
- `Reveal` fades in what a choice adds to a screen. What the screen opened with is simply there.
- Something being dragged follows the finger exactly. Let go, it keeps the finger's speed.
- A Wet Mode zone fills as the finger travels. Full means that letting go counts.
- A gesture the phone takes over, for a call or a notification, never counts.
- One vibration for each thing that happens, always beside a change on the screen.

## Chosen on purpose

| Choice | What it buys | What it costs |
| --- | --- | --- |
| Dark only | One look, readable by the pool | Ignores the phone's light mode |
| Our own tab bar | The brand mark and the swipe between tabs | We maintain what the platform's bar gives for free |
| Settings is a tab | Language is one tap away for a bilingual club | One of four places, for something rarely opened |
| One Alert, on leaving a session | Nothing is lost by accident | One tap more |

## Notifications

- Class reminders are off until the athlete turns them on, and the phone's permission is
  asked for then and never at launch.
- A setting appears only once it does something. Session Swapper and data sharing come
  back when they work.
