# Atlan — iOS

Scaffold for the Atlan Performance iOS app. Built from `ATLAN_iOS_DESIGN_SPEC.md`
and `ATLAN_iOS_ACTION_PLAN.md`, with the corrections from
`ATLAN_CONFLICTS_TO_RESOLVE.md` already applied to the token layer.

```
AtlanApp/
├── Atlan.xcodeproj          Xcode 16 project — file-system synchronized groups,
│                            so new files under Atlan/ appear automatically
├── project.yml              XcodeGen spec (regeneration path only)
├── Atlan/                   App target
│   ├── AtlanApp.swift
│   ├── RootView.swift       Home · Plan · History · Settings — bar or page
│   │                        gesture, capped at 4
│   ├── AtlanDefaults.swift  UserDefaults keys (preferences only, no training data)
│   ├── TrainingPreferences  The one place UserDefaults meets AtlanCore's
│   │                        PlanOptions — zones, default rest, auto-advance
│   ├── Info.plist           UIAppFonts · dark-locked · HealthKit strings
│   ├── Assets.xcassets      AppIcon (the mark on Abyss Navy, flattened) ·
│   │                        atlan-mark (vector, transparent) · phosphor/
│   ├── Resources/            Fonts (4 families) + OFL/MIT licenses
│   └── Features/
│       ├── Today/           ✅ implemented — greeting + the 6-element budget
│       ├── Plan/            ✅ implemented — week arc + day rows, no grid
│       ├── History/         ✅ implemented — the coach + completed sessions
│       ├── Settings/        ✅ implemented — language, notifications, calibration
│       ├── Club/            ✅ implemented — plan and class times, class details
│       ├── WetMode/         ✅ implemented — the running session: countdown-first,
│       │                    auto-advance into rest, ±15s, skip, step-back, 16:1
│       ├── WhySheet/        ✅ implemented — mechanism → prescription → citation
│       ├── Session/         ✅ implemented — blocks, targets, inline "i", summary
│       ├── SessionSwapper/  ✅ sheet + interactive notification
│       └── Onboarding/      ✅ four steps, EN/ES authored in pairs
└── Packages/
    ├── AtlanDesign/
    │   ├── AtlanFoundation  Pure rules: palette, contrast engine, geometry,
    │   │                    voice ratios. No UI framework — builds anywhere.
    │   ├── AtlanDesign      SwiftUI layer: colors, type, glass, components
    │   └── atlan-audit      Dependency-free verification executable
    ├── AtlanCore/           Domain models · club timetable · plan expansion · pace zones ·
    │                        session run state machine · adaptation engine (stubbed)
    └── AtlanContent/        "Why" entries; Citation is non-optional by design
```

## Getting started

```bash
open AtlanApp/Atlan.xcodeproj
```

Select the **Atlan** scheme and an iPhone simulator, then run. Local packages
resolve automatically on first open.

## Verifying the design system

The measurable rules — contrast floors, geometry floors, voice-ratio
consistency — are enforced by an executable that needs no Xcode and no test
framework:

```bash
cd AtlanApp/Packages/AtlanDesign && swift run atlan-audit
```

37 checks. Exits non-zero on failure, so it drops straight into CI.

To regenerate the verified contrast table for the docs:

```bash
cd AtlanApp/Packages/AtlanDesign && swift run atlan-audit --table
```

The same assertions exist as a Swift Testing suite in
`Tests/AtlanFoundationTests` for running inside Xcode.

## Rules the code enforces

These are not conventions — each one fails a build, a test, or the audit.

| Rule | Enforced by |
|---|---|
| No literal hex outside `AtlanBrandHex` | `Color(atlanHex:)` is the only constructor, and it takes a token |
| Buttons cannot choose their own label color | `AtlanFill` pairs fg+bg; `AtlanButton` has no color parameter |
| Every shipped pairing clears WCAG AA | `atlan-audit` · `ContrastTests` |
| Wet Mode geometry stays above platform minimums | `LayoutFloors` suite |
| No `missed` session state exists | `Session.State` has no such case |
| Every "Why" carries a citation | `Citation` is non-optional in `WhyEntry` |
| Reduce Motion is respected | `.atlAnimation(_:value:)` resolves it; use it instead of `.animation` |
| Distances never region-convert | `Measurement.atlanFormatted` (a US simulator rendered 1,000 m as "3,281 ft") |
| Brand fonts actually load | `AtlanFonts.verify()` — reports both "not bundled" and "bundled but unregistered", the two ways a font silently degrades |
| 48pt touch targets | `.atlTouchTarget()` |
| Icons are Phosphor, never substituted | `AtlanIcons.verify()` reports any concept/weight with no vendored glyph |
| Disabled controls stay legible | `AtlanFill.disabled` — a dimmed Coral reads muddy and fails AA |
| Language is never inferred | `AtlanLanguage` has no `.system` case and no `Locale.current` initializer |
| ES/EN strings exist in pairs | `Bilingual` — a string exists in both languages or not at all |

## Applied corrections

The token layer already reflects the conflict resolutions, so the code is
correct regardless of when the source design system catches up:

- **C-01** — primary CTA is Abyss Navy on Coral (5.23:1), not white (2.85:1).
  The pressed state keeps Coral Spark rather than dropping to Coral Dark;
  darkening raises contrast for a white label but *lowers* it for a navy one
  (3.90:1). Press feedback is elevation, which is what the design system
  specifies for the active state anyway. **The audit caught this one.**
- **C-03 / C-07** — `abyssDeep #061A26` is tokenized and Wet Mode renders on it.
  That is what carries the 16.25:1, not Abyss Navy.
- **C-04** — link colors are mode-aware and lighten on a dark canvas.
- **C-05 / C-06** — Wet Mode zones are expressed as a viewport fraction, not the
  unbuildable `320 × 360 px`.
- **C-10** — onboarding is encoded Hero-leading, matching the prose. Confirm the
  direction before re-exporting the case study.
- **C-17c** — CTAs use a Phosphor glyph, not a unicode `→`.

## Verified on device

Built and run on an iPhone 17 simulator (iOS 27). Today and Wet Mode both
render; screenshots reviewed. Six defects were found and fixed only because the
app was actually launched rather than assumed to work:

1. **Primary button pressed state** failed AA (3.90:1) — caught by `atlan-audit`.
2. **Distance rendered as "3,281 ft"** for a 1,000 m swim — `Measurement.formatted`
   region-converts by default.
3. **Montserrat and Outfit never loaded.** Their variable fonts register the Thin
   instance (`Montserrat-Thin`), so `.custom("Montserrat", …)` matched nothing and
   SwiftUI fell back to system without warning. Weights are now set through
   `UIFontDescriptor`'s `wght` variation axis.
4. **Metric chip labels truncated** — a 48pt touch target inside a 77pt chip.
5. **Wet Mode headline truncated** ("1000…"), violating "shrink, never truncate".
   The 104pt floor was derived from a three-digit "100m".
6. **Pause caret pointed right** for a left swipe.

## Debug surfaces

Surfaces that sit behind a gesture, a navigation push, or a notification can be
launched directly. DEBUG-only, so they cannot reach a shipped build.

Every surface wires its callbacks for real and carries a yellow **DEBUG · exit**
pill that drops you into the actual app — no relaunch needed. Launch with no
argument for the normal experience.

```bash
xcrun simctl launch booted com.atlanperformance.atlan -atlanDebugSurface wetMode
```

Accepted values: `wetMode` · `wetModeWork` · `wetModeRest` · `wetModePaused` ·
`sessionSummary` · `sessionDetail` · `plan` · `history` · `settings` ·
`whySourced` · `whyUnsourced` · `swapSheet` · `swapNotification` ·
`onboarding` · `onboardingES` · `onboardingCalibrationES` · `onboardingTunedES`.

First run shows onboarding. To get back to it after it has been completed:

```bash
xcrun simctl spawn booted defaults delete com.atlanperformance.atlan atlan.onboarding.completed
```

The four `wetMode*` surfaces start the same view from a `SessionRun` that has
already been wound forward — mid-set, on a rest, paused with the control panel
up. Nothing about the view behaves differently; it simply starts where a few
swipes would have put it, which is what makes the rest countdown and the skip
paths screenshot-testable without a hand on the device.

### Verifying the interactive notification

Requires a manual permission grant — `simctl` cannot tap the system alert and
exposes no `notifications` privacy service:

1. Launch the app and tap **Allow** on the notification prompt.
2. Then either schedule one from inside the app:
   `xcrun simctl launch booted com.atlanperformance.atlan -atlanDebugSurface swapNotification`
   (fires after 5s), or push one directly with `xcrun simctl push`.
3. Pull the banner down to reveal **Swap it** / **Skip today**.

Neither action is `.destructive` — iOS renders destructive actions red, and
"Skip today" is a legitimate outcome. That is the one place the product's
no-fail-state rule has to hold inside system UI the design system cannot style.

## Open items

| Item | Blocks | Notes |
|---|---|---|
| **C-08** — no app icon | App Store submission | Needs a brand-owner decision: the square wave-glyph derivative must be sanctioned in the brand kit first |
| Adaptation engine is a stub | Session Swapper | Property tests + SME review before any UI ships against it |
| Training is saved on this device only | Multi-device use | iCloud sync is Phase 2 |

## Conventions

- Swift 6 language mode, strict concurrency complete.
- Dark is locked (`.preferredColorScheme(.dark)`). Light exists only for PDF export.
- One motion personality per element — Liquid *or* Precision, never both.
- Coral appears at most once per screen, on the primary action.
- No emoji, no unicode symbols as icons, no hand-drawn SVGs.
- No fail-state vocabulary anywhere: no red "missed", no streaks, no peer
  ranking, no goal-completion bars.
