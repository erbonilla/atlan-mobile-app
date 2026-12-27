# Atlan Performance — iOS

A native SwiftUI app for endurance athletes, built from a documented design system
rather than from screenshots. Swim · open water · triathlon · running.

> "Science-engineered coaching, born from the ocean."

The visual language is **Liquid Precision** — dark, ocean-calm, surgically precise
on data. Dark mode is not a preference here; it is the design.

---

## What makes this repository unusual

Most design systems are a PDF that the code drifts away from. This one is
executable: the rules that can be measured are enforced by a build, a test, or a
dependency-free audit binary, and a violation fails rather than degrades.

| Rule | Enforced by |
|---|---|
| No literal hex outside the token layer | `Color(atlanHex:)` only takes a token |
| Buttons cannot choose their own label color | `AtlanFill` pairs foreground + background |
| Every shipped color pairing clears WCAG AA | `atlan-audit` · `ContrastTests` |
| Wet Mode geometry stays above platform minimums | `LayoutFloors` suite |
| **No `missed` session state exists** | `Session.State` has no such case |
| Every "Why" explanation carries a citation | `Citation` is non-optional in `WhyEntry` |
| Distances never region-convert | `Measurement.atlanFormatted` |
| Brand fonts actually load | `AtlanFonts.verify()` |
| Icons are Phosphor, never substituted | `AtlanIcons.verify()` |
| Language is never inferred from locale | `AtlanLanguage` has no `.system` case |
| ES/EN strings exist in pairs or not at all | `Bilingual` takes both at the constructor |

The design position behind several of these: **no fail-state vocabulary anywhere.**
No red "missed", no streaks, no adherence percentages, no peer ranking, no
goal-completion bars. A skipped session is a legitimate outcome and is rendered in
the same typeface, weight, and color as a completed one.

---

## Structure

```
atlan-app/
├── AtlanApp/                        The Xcode project
│   ├── Atlan/                       App target — four roots + modal surfaces
│   │   └── Features/
│   │       ├── Today/               The morning glance — a 6-element budget
│   │       ├── Plan/                The week as an arc, not a grid calendar
│   │       ├── History/             A record, not a scorecard
│   │       ├── Settings/            A root, not a folder
│   │       ├── WetMode/             The running session — wet hands, direct sun
│   │       ├── Session/             Detail · summary
│   │       ├── SessionSwapper/      Life happens — sheet + interactive notification
│   │       ├── WhySheet/            Mechanism → prescription → citation
│   │       └── Onboarding/          Four steps, EN/ES authored in pairs
│   └── Packages/
│       ├── AtlanDesign/             Tokens, components, and a verification binary
│       ├── AtlanCore/               Domain models · plan expansion · run state machine
│       └── AtlanContent/            "Why" entries; every one carries a source
└── Atlan Design System/             The source system — tokens, previews, web UI kit
```

`AtlanFoundation` (inside `AtlanDesign`) holds the pure rules — palette, contrast
engine, geometry, voice ratios — with no UI framework import, so it builds and
tests anywhere.

---

## Getting started

Requires Xcode 16+ and an iOS 18+ simulator. Local packages resolve on first open.

```bash
open AtlanApp/Atlan.xcodeproj
```

Select the **Atlan** scheme and run.

### Verifying the design system

The measurable rules are checked by an executable that needs neither Xcode nor a
test framework, so it drops straight into CI:

```bash
cd AtlanApp/Packages/AtlanDesign && swift run atlan-audit
```

37 checks. Exits non-zero on failure.

### Debug surfaces

Surfaces that normally sit behind a gesture, a navigation push, or a notification
can be launched directly. DEBUG-only, so they cannot reach a shipped build.

```bash
xcrun simctl launch booted com.atlanperformance.atlan -atlanDebugSurface wetMode
```

See [`AtlanApp/README.md`](AtlanApp/README.md) for the full list and for the six
defects that were found only because the app was actually launched rather than
assumed to work.

---

## Documentation

| Document | What it covers |
|---|---|
| [`ATLAN_iOS_DESIGN_SPEC.md`](ATLAN_iOS_DESIGN_SPEC.md) | The spec the app is built from — IA, tokens, motion, per-surface voice ratios |
| [`ATLAN_iOS_ACTION_PLAN.md`](ATLAN_iOS_ACTION_PLAN.md) | Build sequence and phasing |
| [`ATLAN_CONFLICTS_TO_RESOLVE.md`](ATLAN_CONFLICTS_TO_RESOLVE.md) | 18 contradictions found across the case studies and design system, with fixes |
| [`ATLAN_UPSTREAM_UPDATES.md`](ATLAN_UPSTREAM_UPDATES.md) | Changes the design system and case studies still need to absorb |
| [`AtlanApp/README.md`](AtlanApp/README.md) | Engineering detail — conventions, enforced rules, debug surfaces |

The conflicts document is worth reading first if you want the honest version of
how this project went: a published 11.8:1 contrast figure that did not reproduce,
a primary CTA that failed AA at 2.85:1, and touch zones specified at a size no
iPhone can fit.

---

## Status

Phase 1 — the surfaces are built and run on device. Not shipped.

| Open item | Blocks |
|---|---|
| App icon needs brand-owner sign-off (`C-08`) | App Store / TestFlight |
| Adaptation engine is a stub | Session Swapper going live |
| Workouts, load and recovery figures are sample content until an athlete chooses their club classes | Real use without the club |
| WhatsApp and class wording needs Edgar's approval, and Tuesday's exact first date is not set | Club release |
| Training is saved on this device only — iCloud sync is Phase 2 | Multi-device use |
| Spanish needs a native ES copy review | The bilingual claim |

---

## Credits

Design system, iOS architecture, and build: Edgar Bonilla.
Typefaces are Montserrat, Lato, Outfit, and Roboto Mono, all under the SIL Open
Font License — see [`AtlanApp/Atlan/Resources/Licenses`](AtlanApp/Atlan/Resources/Licenses).
Icons are [Phosphor](https://phosphoricons.com) (MIT), vendored rather than linked.

Atlan Performance brand assets are the property of the brand owner and are not
covered by any open-source license in this repository.
