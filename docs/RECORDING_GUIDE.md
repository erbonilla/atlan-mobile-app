# Atlan — Screen Recording Guide

**Purpose:** produce two shareable recordings of the Atlan iOS app — a short
recruiter cut and a longer walkthrough for testers and users.
**Verified against:** Mac mini (Apple M4) · macOS 27.0 (`26A5388g`) · Xcode 27.0 beta (`27A5228h`) · iPhone 17 simulator on iOS 27.0

Every command below was run on this machine. Where Xcode 27 changed a command
from its older form, the guide uses the new one and says so.

---

## 0 · Before you start — the one manual step

**The notification permission dialog will cover your first frame.** On launch,
`RootView` requests notification authorization, and iOS puts a system alert over
the app. `simctl` cannot tap it — there is no privacy service for notifications,
so it must be answered by hand, once.

1. Boot the simulator and open **Atlan**.
2. Tap **Allow** on *"Atlan" Would Like to Send You Notifications*.
3. Done — the answer persists for the life of the install.

> ⚠️ **Never uninstall the app between takes.** Uninstalling clears the
> notification answer along with the app container, and the dialog comes back.
> To reset state between takes, rewrite the defaults keys (§2) instead.

---

## 1 · Environment check

Confirm the simulator is up and the app is installed:

```bash
xcrun simctl list devices booted
```

You should see `iPhone 17 (…) (Booted)`. If nothing is booted:

```bash
xcrun simctl boot "iPhone 17" && open -a Simulator
```

Confirm the app is present:

```bash
xcrun simctl appinfo booted com.atlanperformance.atlan | grep CFBundleDisplayName
```

If it is missing, build and install it:

```bash
cd ~/Documents/atlan-app/AtlanApp && xcodebuild -project Atlan.xcodeproj -scheme Atlan -destination 'generic/platform=iOS Simulator' -configuration Debug build
```

Then install the product from DerivedData (the path is printed at the end of the
build; the default location is under `~/Library/Developer/Xcode/DerivedData/`).

---

## 2 · Pre-flight — a clean, repeatable state

Run these before **every** take. They cost two seconds and save a re-shoot.

### Freeze the status bar

This is the single highest-value step. It replaces the live clock, battery, and
signal with Apple's marketing-standard values, so the top of every frame is
identical across takes and across days.

```bash
xcrun simctl status_bar booted override --time "9:41" --dataNetwork wifi --wifiMode active --wifiBars 3 --cellularMode active --cellularBars 4 --operatorName "" --batteryState charged --batteryLevel 100
```

To undo it afterwards:

```bash
xcrun simctl status_bar booted clear
```

### Set the language

English take:

```bash
xcrun simctl spawn booted defaults write com.atlanperformance.atlan atlan.language -string en
```

Spanish take — swap `en` for `es`.

### Reset onboarding (only for the onboarding shot)

```bash
xcrun simctl spawn booted defaults write com.atlanperformance.atlan atlan.onboarding.completed -bool false
```

To skip onboarding and land straight on Home, set it back to `true`.

> Use `defaults write … -bool false`, **not** `defaults delete`. Delete errors
> out when the key does not exist yet, and it does not exist on a fresh install.

### Relaunch so the changes take

```bash
xcrun simctl terminate booted com.atlanperformance.atlan; xcrun simctl launch booted com.atlanperformance.atlan
```

---

## 3 · Recording

### The command

⚠️ **In Xcode 27, `recordVideo` lives under the `io` subcommand.** The bare
`xcrun simctl recordVideo …` form returns *"Unrecognized subcommand."*

```bash
xcrun simctl io booted recordVideo --codec=h264 --mask=black ~/Desktop/atlan-raw.mov
```

Press **Ctrl-C** in that terminal to stop. The file is written on stop.

| Flag | Why |
|---|---|
| `--codec=h264` | **Do not omit this.** The default is HEVC, which fails to play inline on many browsers, in Slack previews, and on older Windows machines — exactly the audience you are sending this to. |
| `--mask=black` | Renders the rounded corners and Dynamic Island cutout as black instead of leaving an unmasked rectangle. |

### Alternative: QuickTime Player

If you want to record the Simulator window *with* the device bezel, or capture
narration at the same time:

**File → New Screen Recording** → Options → set the microphone → record the
Simulator window. Slower and larger, but it keeps the device frame, which some
portfolios prefer.

### Alternative: macOS capture toolbar

`Cmd + Shift + 5` → **Record Selected Portion** → drag around the Simulator.
Useful for a quick clip; less precise framing than `simctl`.

---

## 4 · Shot list A — the recruiter cut

**Target: 60–90 seconds. No narration.** A recruiter watches muted, on a phone,
for fifteen seconds before deciding. Lead with the thesis, not the login.

Set `onboarding.completed = true` and language `en` before this take.

| # | Screen | Action | Hold | What it proves |
|---|---|---|---|---|
| 1 | **Home** | Land on it. Do nothing. | 4s | The 6-element budget — greeting, one session, one chart, three chips. No rings, no streak, no badge. |
| 2 | **Home** | Tap the ⓘ on the session card | 2s | The "Why" affordance exists and is quiet |
| 3 | **Why sheet** | Let it settle; scroll to the citation | 5s | Mechanism → prescription → **source**. Every claim is attributed. |
| 4 | — | Dismiss the sheet | 1s | |
| 5 | **Home** | Tap **START SESSION** | 1s | The single Coral CTA |
| 6 | **Wet Mode — ready** | Hold | 3s | 144pt numerals, two zones, "tap or swipe" |
| 7 | **Wet Mode — work** | Tap the right zone to complete a rep | 6s | The countdown *is* the headline; auto-advance into rest |
| 8 | **Wet Mode — rest** | Let the rest run down on its own | 5s | The set carries itself; the athlete never taps to find out where they are |
| 9 | **Wet Mode** | Pull down hard on the top half | 3s | The pause control panel — skip, step back, end |
| 10 | — | Resume, then end the session | 3s | |
| 11 | **Session summary** | Hold | 5s | **The money shot.** "Session logged." No score, no confetti, no percentage, no red. |
| 12 | **Plan** | Swipe to the Plan tab, scroll one screen | 6s | A list of days, not a grid. Find the **skipped** Wednesday — labelled in Foam, same weight as every other row. |
| 13 | **Settings** | Swipe to Settings, tap **Español** | 2s | |
| 14 | **Home** | Swipe back to Home | 5s | **The second money shot.** Whole app in Spanish — "BUENAS NOCHES", "HOY · PISCINA", "Carga en curso". |

**Why this order:** it opens on restraint, proves rigour (the citation), shows the
hardest engineering problem (Wet Mode), lands the product's actual position (a
partial session rendered without judgement), and closes on a capability most
portfolios never demonstrate.

---

## 5 · Shot list B — the user / tester walkthrough

**Target: 3–4 minutes. Narrated.** For testers, the brand owner, and anyone who
needs to know what to try.

Set `onboarding.completed = false` before this take.

| # | Screen | Action | Narration beat |
|---|---|---|---|
| 1 | **Onboarding 01 — Language** | Hold, then tap **English** | "Language is chosen, never inferred from your region." |
| 2 | **Onboarding 02 — Welcome** | Read, tap **Begin** | The one Hero-leading screen in the product |
| 3 | **Onboarding 03 — Calibration** | Answer all four | "Four questions, no scoring, no right answers." |
| 4 | **Onboarding 03** | Tap the back caret | "Every step after the first can be corrected." |
| 5 | **Onboarding 04 — Tuned** | Hold, tap through | "It shows you what the calibration actually changed." |
| 6 | **Home** | Full tour of all six elements | Name each one and what it deliberately replaced |
| 7 | **Metric chips** | Tap the ⓘ on Consistency | "Every number has a 'why' one tap away." |
| 8 | **Session detail** | Tap the card body | Blocks, target pace, send-off |
| 9 | **Wet Mode** | Full run — start, complete, rest, ±15s, skip | "Wet hands, direct sun, phone in a pouch." Show the ±15s release valve. |
| 10 | **Control panel** | Pull down, show **Previous step** | "Mis-swipes are recoverable." |
| 11 | **Summary** | Hold | Read the tone rule out loud |
| 12 | **Plan** | Scroll the full week | Point at the skipped day and say what is *not* there |
| 13 | **History** | Open a coach message | "Coaching is async, and it never becomes a badge." |
| 14 | **Settings** | Walk the sections; toggle **pace zones** on | Show the steppers appearing |
| 15 | **Settings** | Switch to **Español** | |
| 16 | **All four tabs** | Re-walk them in Spanish | "Chrome follows your language. Coach messages stay as your coach wrote them." |

### Optional: the Session Swapper

It arrives by notification, so it needs a debug launch:

```bash
xcrun simctl launch booted com.atlanperformance.atlan -atlanDebugSurface swapSheet
```

> ⚠️ **Debug surfaces stamp a yellow `DEBUG · exit` pill on screen.** Never use
> them in the recruiter cut. In the walkthrough, either crop it out or say what
> it is — an undisclosed debug artifact reads as an unfinished app.

---

## 6 · Post-production

Neither `ffmpeg` nor `gifski` is installed on this machine. For trimming only,
QuickTime is enough:

**QuickTime → Edit → Trim** (`Cmd + T`) → drag the handles → **File → Export As → 1080p**.

For compression, looping GIFs, or side-by-side EN/ES comparisons, install the tools:

```bash
brew install ffmpeg gifski
```

Compress for email and Slack (targets roughly 5–10 MB per minute):

```bash
ffmpeg -i ~/Desktop/atlan-raw.mov -vcodec libx264 -crf 26 -preset slow -pix_fmt yuv420p -movflags +faststart ~/Desktop/atlan-recruiter.mp4
```

`-pix_fmt yuv420p` and `+faststart` are what make it play inline everywhere
rather than downloading first.

Make a looping GIF for a README or a portfolio tile (keep it under 15 seconds):

```bash
ffmpeg -i ~/Desktop/atlan-raw.mov -t 12 -vf "fps=20,scale=420:-1:flags=lanczos" -f yuv4mpegpipe - | gifski -o ~/Desktop/atlan-loop.gif --fps 20 --quality 90 -
```

---

## 7 · Where to put the finished files

| Destination | Use | Notes |
|---|---|---|
| **GitHub README** | A short GIF near the top | Keep under ~10 MB; GitHub will not autoplay video |
| **Vercel case study** | The full MP4, embedded | Pairs with the existing case study HTML bundles |
| **Appetize.io** | An *interactive* browser demo | Upload a simulator build and visitors tap through the real app |
| **TestFlight** | The real app on real phones | Requires the $99/yr Apple Developer Program and resolving `C-08`, the app icon sign-off |
| **Direct file** | Recruiters, email | MP4 only — never `.mov` with HEVC |

---

## 8 · Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `Unrecognized subcommand: recordVideo` | Xcode 27 moved it | Use `simctl io booted recordVideo …` |
| Video will not play for the recipient | Default HEVC codec | Re-record with `--codec=h264`, or transcode with the `ffmpeg` command in §6 |
| Notification alert covers the first frame | Authorization undetermined | Tap **Allow** once by hand; never uninstall afterwards |
| Yellow `DEBUG · exit` pill on screen | Launched via `-atlanDebugSurface` | Relaunch with no launch argument |
| Clock/battery differ between takes | No status bar override | Run the §2 override before each take |
| Onboarding will not reappear | Flag still `true` | `defaults write … atlan.onboarding.completed -bool false`, then relaunch |
| `defaults delete` errors | Key does not exist on a fresh install | Use `defaults write … -bool false` instead |
| Rounded corners look wrong | Mask policy | Add `--mask=black` |
| App is in the wrong language | Defaults not reread | Terminate and relaunch — the value is read at launch |

---

## 9 · Quick reference

```bash
xcrun simctl status_bar booted override --time "9:41" --dataNetwork wifi --wifiMode active --wifiBars 3 --batteryState charged --batteryLevel 100
```

```bash
xcrun simctl spawn booted defaults write com.atlanperformance.atlan atlan.language -string en
```

```bash
xcrun simctl terminate booted com.atlanperformance.atlan; xcrun simctl launch booted com.atlanperformance.atlan
```

```bash
xcrun simctl io booted recordVideo --codec=h264 --mask=black ~/Desktop/atlan-raw.mov
```

```bash
xcrun simctl status_bar booted clear
```
