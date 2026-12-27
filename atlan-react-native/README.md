# Atlan for iOS and Android

The Atlan app in React Native: the same screens, words and behaviour as the SwiftUI
app in [`../AtlanApp`](../AtlanApp), from one codebase that runs on both platforms.
It installs beside the SwiftUI app, as `com.atlanperformance.atlan.rn`, and keeps its
own data.

## Run it

Needs Node 22, plus Xcode for iOS or Android Studio for Android.

```bash
npm install
npm run ios       # builds and opens the iOS simulator
npm run android   # builds and opens an Android emulator
```

### On a real phone

- **iPhone:** connect it to a Mac, then run
  `npx expo run:ios --device --configuration Release`. A free Apple account is enough to
  sign the app, which then opens for 7 days before it has to be installed again. The app
  leaves out remote notifications, because a free account can't sign for them. Class
  reminders are set on the phone itself and don't need them.
- **Android:** open the newest run of the React Native workflow on GitHub, download
  `app-release.apk` and open it on the phone. Or connect the phone and run
  `npx expo run:android --device --variant release`.

`ios/` and `android/` are generated from `app.json` and are not committed. Change
`app.json`, and never the generated projects.

## Check it

```bash
npm run typecheck
npm run lint
npm test
npx hig-doctor .
```

`npm test` covers the session timer, plans, history and club classes, and taps through
the whole app. On a pull request, GitHub also builds the app, runs it on an iPhone
simulator and an Android emulator, and walks through `.maestro/`, once with the phone's
text at its largest. The screenshots are attached to each run.

## Find your way

| Folder | What it holds |
| --- | --- |
| `src/app` | Routes only. One file for each screen, sheet or tab. |
| `src/screens` | The screens. `wet-mode` is the in-pool display. |
| `src/components` | The shared pieces: buttons, cards, rows, icons. |
| `src/core` | Training rules with no React in them. Ported from `AtlanCore`. |
| `src/state` | What is saved on the phone, and the hooks that read it. |
| `src/theme` | Colour, type, spacing and motion from the Atlan design system. |

- Copy sits beside the screen that shows it, always in both languages, through
  `bilingual(english, spanish)`.
- Icons come from the SwiftUI app's Phosphor set. After changing the list in
  `scripts/generate-icons.mjs`, run `npm run icons`.
- In development, `atlan://debug` offers a session swap. As in the SwiftUI app, nothing
  offers one by itself yet.

## Design

[`MOBILE-DESIGN.md`](MOBILE-DESIGN.md) holds the navigation plan and the design rules.
`design-baseline.json` is the latest design review, for the next one to compare with.

## Design skills

`skills-lock.json` pins the Claude Code skills used to build and review this app.
Restore them with `npx skills install`.

- [expo/skills](https://github.com/expo/skills): how to build with Expo and Expo Router.
- [draftbit/mobile-taste-skill](https://github.com/draftbit/mobile-taste-skill): a design
  review made for React Native.
- [ehmo/platform-design-skills](https://github.com/ehmo/platform-design-skills): the iOS
  and Android platform guidelines.
- [raintree-technology/hig-doctor](https://github.com/raintree-technology/hig-doctor):
  Apple's guidelines, and the `hig-doctor` check.
