# Atlan Performance — iOS App Design Specification

**Platform:** iOS 18+ (built against the iOS 26 SDK) · iPhone-first · watchOS companion
**Visual language:** "Liquid Precision" — dark, ocean-calm, surgically precise on data
**Voice:** Sage 70 / Hero 30 baseline, with documented per-surface ratios
**Companion doc:** `ATLAN_iOS_ACTION_PLAN.md`

---

## 1. Design thesis

The dashboard budget from Fig. 04 of the deep-dive study is the whole design brief compressed into four numbers:

> **21 elements → 6 · 5 charts → 1 · 4 pressure mechanics → 0 · 0 "Why" affordances → 4**

Minimalism here is not an aesthetic preference. It is *subtraction with redirection*: every removed element has a destination — relocated one tap below, consolidated into a state summary, or cut because it served a user Atlan isn't built for. The iOS app inherits that budget literally.

The organizing question for every screen: **what does the user need to decide in the next ten seconds?**

---

## 2. Information architecture

The case study explicitly rejected calendar-first, programs-first, and metrics-first IAs. What survived is a **moment-first** structure — four roots, reached by a labelled bottom bar *or* the horizontal page gesture, and never a six-tab bar.

```
FIRST RUN  (gated on a UserDefaults flag; the app does not exist until it ends)
    Language → Welcome → Calibration → Tuned ──► TODAY

┌─ HOME  (root, launch destination — TodayView; first in the bar)
│   ├─ Wordmark + date          (type-only lockup; the stacked mark needs 60pt)
│   ├─ Greeting                 (the "home" the landing root needs — no name,
│   │                            no streak, no exhortation)
│   ├─ Session detail ──────► "Why" sheet          (bottom sheet, .medium/.large)
│   │       └─ Start session ─► WET MODE           (fullScreenCover, own surface)
│   │                              └─ Session summary
│   ├─ Weekly arc ───────────► "Why · Weekly load" sheet
│   └─ 3 metric chips ───────► "Why" sheet each    (Load · Consistency · Recovery)
│
├─ PLAN
│   └─ Week arc → day rows → session detail        (a list of days, not a grid)
│
├─ HISTORY
│   ├─ Coach inbox        (relocated off the dashboard — async, not glanceable)
│   └─ Completed sessions + volume totals          (no adherence %, no streak)
│
└─ SETTINGS
    ├─ Language · Notifications · Units · Calibration (re-runnable) · Privacy
    ├─ Pace zones     (opt-in; recalculates every target and countdown)
    └─ Timing         (default rest · advance when the clock runs out)

INTERRUPTS (not in the hierarchy — they arrive)
    ├─ Session Swapper     (interactive notification → sheet)
    ├─ Live Activity       (active session, Dynamic Island)
    └─ Widgets             (home + Lock Screen)
```

**Why a four-tab bar, and why not six.** Six tabs is six decisions on landing — the exact failure the deep-dive attributes to the category-typical dashboard, and it remains rejected. Four is where this stops, and `AtlanTabBar` asserts it.

The fourth arrived by splitting "You", which was a folder: coach, history, settings, calibration, behind one label named after the athlete. Folders in a nav bar are how a four-tab bar becomes a six-tab bar one merge at a time. Settings in particular is what an athlete reaches for mid-annoyance — the 6 AM reminder that fired on a rest day — and burying it two taps deep served nobody.

This revises the original position, which was that the roots should be reachable by gesture alone with three dots to mark position. That argument conflated *how many* destinations with *whether they are labelled*, and the gesture-only version failed on three counts:

- **Discoverability.** The dots said other places existed without saying what they were. Nothing on Today named "Plan" or "Settings".
- **Accessibility.** A horizontal page swipe is not available to VoiceOver or Switch Control users in any equivalent form. Labelled buttons are.
- **Cost.** The claimed saving was "zero persistent chrome", but the dots were already persistent chrome — roughly 20pt of it, doing less.

The bar is ~64pt of glass at the `strong` variant, applied with `safeAreaInset` so every root's scroll content ends above it. Today still owns 100% of the first screen above the bar, and the page gesture still works — both routes drive the same selection. Selection is carried on three channels — icon weight (fill vs regular), colour, and an underline mark — so it never rests on hue alone.

**First run is onboarding, not Today.** The four-step flow was built and never wired in, so every launch — including the very first — opened on a Coral "Start session" for a plan the athlete had not been introduced to and a language they had not chosen. It is gated on a `UserDefaults` flag and is not skippable: before step 01 there is no chosen language, so there is no correct copy to render behind it.

**Bar order is Home · Plan · History · Settings**, and it is also the page order of the swipe. Home leads because it is the launch destination: a landing root sitting second reads as a detour from whatever the first tab is. The label is "Home" while the screen stays `TodayView` — the *screen* is still the moment-first dashboard the case study specifies, and its session card still reads "Today · Pool". Only the bar label changed, because "Home" is what a landing root is called in a nav bar.

**Not on the bar:** a start-session button (Home owns the one Coral CTA), a coach badge (notification counts are outside the element budget), and any modal surface — Wet Mode and the Swapper take the whole screen, and a nav bar under them would offer a way to wander off mid-set.

### 2.1 The mark

The brand mark ships in two forms and the choice between them is geometric, not stylistic. `atlan_logo_bk.svg` is a **stacked** lockup — the word sits above the wave — so at any given height the word occupies roughly a third of it. At the 30pt a header row allows, "atlan" renders about 10pt tall and reads as a smudge. `AtlanLogo.minimumHeight` is therefore **60pt**, enforced in code: ask for the mark smaller and you get the type-only wordmark instead, because an illegible logo is worse than a legible one in a different form.

So: the **mark** where there is room — onboarding at 72pt, and the app icon. The **wordmark** in chrome, where it shares a row with a date. The app icon is the mark on a full-bleed Abyss Navy square rather than the circular badge: iOS masks its own squircle, and transparent corners render black. It is flattened to opaque RGB, since App Store validation rejects a marketing icon carrying an alpha channel at all.

---

## 3. Design tokens → Swift

Ported 1:1 from `Atlan Design System/colors_and_type.css`. This is the only place color, spacing, or motion is defined.

### 3.1 Color

| Token | Hex | Role | iOS notes |
|---|---|---|---|
| `abyssNavy` | `#0B2A3C` | App canvas | `.background` everywhere |
| `abyssLight` | `#0F3A50` | Card / raised surface | `--bg-2` |
| **`abyssDeep`** | `#061a26` | **Wet Mode canvas only** | *Missing from the CSS — add it* |
| `tideTeal` | `#0E8A9A` | Accent, data lines, secondary CTA | **Never** text < 18pt on dark |
| `coralSpark` | `#FF6A3D` | Primary CTA, focus ring, threshold | One per screen, maximum |
| `coralDark` | `#E0552D` | Coral pressed | |
| `tealDark` | `#0A6B78` | Teal pressed | |
| `foam` | `#ECF7F8` | Primary text on dark | |
| `foam72 / foam50` | 72% / 50% Foam | Secondary / muted text | |
| `hairline` | `rgba(14,138,154,0.20)` | Borders — tinted, never gray | |

**Measured contrast** (WCAG 2.x relative luminance, computed from these hexes):

| Pair | Ratio | Standard |
|---|---|---|
| Foam on Abyss Deep (Wet Mode) | **16.0 : 1** | Exceeds AAA — matches the published claim exactly |
| Abyss Navy on Foam | **13.6 : 1** | Exceeds AAA — *published figure says 11.8:1; see conflict 6.2* |
| Foam on Abyss Light (`--bg-2`) | **11.0 : 1** | Exceeds AAA |
| Tide Teal on Abyss Navy | ~3.8 : 1 | **Large text / non-text only** — the locked hard rule |

### 3.2 Typography

Four families, strict role separation, all Dynamic-Type-relative.

| Role | Family / weight | Size | Case | SwiftUI |
|---|---|---|---|---|
| Wordmark | Outfit 700 | — | **lowercase only** | `.atlanLogo` — never body or heading |
| Display | Montserrat 800 | 44–72pt fluid | UPPERCASE | `.custom("Montserrat", relativeTo: .largeTitle)`, tracking −0.02em |
| H1 / H2 / H3 | Montserrat 800/700/700 | 32 / 24 / 20pt | UPPERCASE | tracking −0.02em |
| Eyebrow | Montserrat 700 | 12pt | UPPERCASE | tracking +0.08em, Tide Teal |
| Body | Lato 400 | 16pt | Sentence case | `relativeTo: .body` |
| Small / caption | Lato 400/300 | 14 / 12pt | Sentence case | |
| **Data** | Roboto Mono 400/500 | contextual | — | `.monospacedDigit()`, tabular numerics |
| **Wet Mode headline** | Montserrat 800 | **144pt** | — | Auto-shrink floor **72pt**; unit rendered separately at 0.34× |

Headings are always uppercase ("Team Bold"). Body is always sentence case. Lowercase appears **only** in the `atlan` wordmark.

### 3.3 Spacing, radii, elevation

8pt base: `xs 8 · sm 16 · md 24 · lg 32 · xl 48 · 2xl 64 · 3xl 96`.
Radii: `sm 4 · md 8 · lg 16 · xl 24 · full`. Cards `lg`. Buttons `md`. Pills `full`.
Cards on dark: 1pt hairline border + `shadow-md` at rest → `shadow-lg` on press, plus the inset top highlight (`inset 0 1px 0 rgba(236,247,248,0.10)`) — the "glass lip." Data cards get an optional 4pt Tide Teal left stripe.

### 3.4 Motion — two personalities, never mixed on one element

| Personality | Curve | Duration | Where |
|---|---|---|---|
| **Liquid** | `cubic-bezier(0.25, 0.46, 0.45, 0.94)` | 0.6s | Sheet presentation, page transitions, card lifts, the weekly arc drawing itself |
| **Precision** | `cubic-bezier(0.4, 0, 0.2, 1)` | 0.2s | Button press, set completion, metric counters, data updates |
| Hover/press feedback | ease-out | 0.3s | `translateY(-2pt)` lift; press *returns to rest*, never scales below 1.0 |

No springs that overshoot. No bounce. Buttons "land," they don't click. Both primitives collapse to instant under `accessibilityReduceMotion`.

### 3.5 Glass

`--glass-bg` (70% Abyss Navy + 16pt blur) for cards and sheets · `subtle` (50% + 12pt) for tooltips · `strong` (85% + 24pt) for nav and overlays · `accent` (25% Tide Teal + 12pt) for highlights. Always paired with the inset top highlight.

On iOS 26, the system's Liquid Glass material is a natural fit for the brand's glassmorphism — use `.glassEffect()` with an Abyss Navy tint where the system provides it, and the token-defined `.ultraThinMaterial` + tint overlay where it doesn't. Under **Reduce Transparency**, every glass surface falls back to 95% opaque Abyss Navy. Blur drops 16 → 12pt on smaller devices per the design system's mobile note.

---

## 4. Component inventory

| Component | Spec |
|---|---|
| `AtlanCard` | `bg-2`, 1pt hairline, radius 16, padding 32, shadow-md → lg, glass lip |
| `AtlanMetricChip` | Label (eyebrow) · value (Roboto Mono) · state word · trailing **"i"** — 22pt glyph, **Tide-outlined, never Coral** |
| `AtlanButton` | `.primary` Coral (one per screen) · `.secondary` Teal · `.outline` · `.ghost`. 48pt min height, radius 8, uppercase Montserrat |
| `AtlanWhySheet` | Bottom sheet, `.medium`/`.large` detents, underlying context stays visible. Mechanism → prescription → **citation (author · year · page range)** |
| `AtlanArcChart` | The single surviving chart. Tide Teal solid line, Coral dashed threshold, circle markers, direct labels — Color Blind Protocol satisfied without color alone |
| `AtlanSwipeZone` | Wet Mode. Gross-motor target, 120pt threshold, directional, haptic on commit |
| `AtlanOfflinePill` | Always visible in Wet Mode. Reports **cache status**, never speculates about it |
| `AtlanSessionRow` | Day · title · description · stats. States: done / next / open — **no "missed", no red** |
| `AtlanLanguageToggle` | Two options, equal type weight, equal button shape, **neither pre-selected** |

---

## 5. Screen specifications

### 5.1 Today — the morning glance · Sage 80 / Hero 20

Six elements. That is the budget, and it is enforced in review.

```
┌─────────────────────────────────┐
│  atlan.            Tuesday · May 26  │  ← quiet header: wordmark + date. No nav, no badges.
│                                 │
│  ╭───────────────────────────╮  │
│  │ TODAY · POOL           (i) │  │  ① Today's session
│  │ 1,000m                     │  │     Distance in Roboto Mono, the largest thing here
│  │ Threshold · ~30 min        │  │
│  │  ┌──────────────────────┐  │  │
│  │  │  START SESSION   ▸   │  │  │     The ONLY Coral element on the screen
│  │  └──────────────────────┘  │  │
│  ╰───────────────────────────╯  │
│                                 │
│  WEEKLY ARC                (i)  │  ② The one surviving chart
│  ╭───────────────────────────╮  │     Teal arc, Coral dashed threshold,
│  │      ╱‾‾‾╲___╱‾‾╲         │  │     "this week" anchor. The Wednesday that
│  │  Load on track            │  │     didn't happen is absorbed into the curve —
│  ╰───────────────────────────╯  │     it is not rendered as a wound.
│                                 │
│  ╭─────────╮╭─────────╮╭──────╮ │  ③④⑤ Three metric chips
│  │ LOAD (i)││CONSIST(i)││REC(i)│ │     Load · On track / Week 18 of 24
│  │On track ││ 72 days ││ Good │ │     Consistency · 72 days, sustainable pattern
│  ╰─────────╯╰─────────╯╰──────╯ │     Recovery · Good, sleep 7h32 avg
└─────────────────────────────────┘
```

**Four "Why" affordances** — session + three chips. Each opens the sheet in §5.3.

**Explicitly absent, per the element accounting in Fig. 04:** streak counter, peer comparison, percentile rank, notification badge, goal-progress bar, CTL/ATL/TSB strip, HR-zone pie, power curve, sleep bars, six-tab nav, inline coach panel. Each has a documented destination or a documented reason for removal.

### 5.2 Session detail · Sage 80 / Hero 20

Header (date · discipline · distance · duration), then warm-up / main set / cool-down blocks with per-block duration, then target pace and send-off as a two-column data row. The `(i)` sits *inline with the term it explains* — "threshold" — not floating in a separate column. Outlined, not filled: quiet enough to ignore, visible enough to find. `START SESSION` is the single Coral element.

### 5.3 The "Why" sheet · **Sage 95 / Hero 5 — the strongest Sage surface in the product**

A bottom sheet, not a modal takeover: the session view stays partially visible behind it. The user is still in their workout context, not interrupted by it.

Structure, in fixed order:
1. **Eyebrow** — "Depth · Threshold"
2. **Mechanism** — what the adaptation actually is, prose, no hedging
3. **Bullets** — the physiological specifics
4. **Prescription** — the standard dose and why the recovery is partial
5. **Reference** — `Maglischo, E. W. (2003). Swimming Fastest (2nd ed.). Champaign, IL: Human Kinetics, pp. 348–356.` Tappable, deep-links to the publisher.

**Zero motivational copy.** No "great question!", no warmth, no encouragement. Mechanism first, prescription second, attribution third.

**Citation discipline — four operating rules, enforced at the data layer:**
1. Author, year, page range. The reader finds the source in under 60 seconds.
2. Textbook, peer-reviewed paper, or systematic review only. No blogs, no podcasts, no tertiary sources.
3. One citation per concept, not per claim. Density above one means the explanation needs editing.
4. The citation is visible at the same scroll depth as the claim — never footer-buried.

A `Why` model without a valid `Citation` **fails to compile into the content bundle.** "Every 'why' carries a source, or the 'why' doesn't ship."

### 5.4 Wet Mode · **Sage 90 / Hero 10**

Auto-activates when a swim session starts. Presented as a `fullScreenCover` with no dismiss gesture except the deliberate exit.

```
┌─────────────────────────────────┐
│ ●  Offline · Cached      9:41   │  Always-visible cache state
│                                 │
│         SET 2 OF 4 · THRESHOLD  │
│                                 │  TOP HALF: display only.
│          1 0 0 m                │  Zero tappable elements.
│         ▔▔▔▔▔▔▔▔▔               │  144pt Montserrat 800.
│                                 │  Glanceable from arm's length,
│      1:32   target 1:35         │  through chlorine-beaded goggles.
│                                 │
├────────────────┬────────────────┤
│                │                │  BOTTOM HALF: two swipe zones.
│   ◀  PAUSE     │   COMPLETE  ▶  │  ~196 × 400 pt each ≈ 40× the
│                │   ▓▓ CORAL ▓▓  │  44×44pt HIG minimum.
│                │                │  Direction determines action.
└────────────────┴────────────────┘
```

| Floor | Value | Rationale |
|---|---|---|
| Touch zone | **~196 × 400 pt** (one quarter of the viewport) | The user doesn't tap — they sweep the bottom half. ≈40× the HIG minimum. *(Restated from the source's `320×360px`, which cannot fit two side-by-side zones on a 393pt-wide iPhone — see conflict 6.1)* |
| Contrast | **16 : 1** — Foam `#ECF7F8` on Abyss Deep `#061a26` | Verified. Exceeds AAA on every text element, readable at 60° glare |
| Headline | **144pt**, auto-shrink floor **72pt** | Number and unit render separately (unit at 0.34×) so digits stay dominant. The floor was originally specified as 104pt from a three-digit "100m" — a four-digit distance plus unit truncated on device, so the floor is now set by what fits. Shrink, never truncate |
| Offline persistence | **100%** | Timer, current set, target pace cached locally. Architectural rule, not a feature |
| Swipe threshold | **120pt** | Rejects water droplets and finger drag from goggle adjustment |

**Gesture grammar — two actions, one motion.** The bottom half is two zones and never more:

| State | Left zone | Right zone |
|---|---|---|
| Ready | — (full-width) | **Start** |
| Work step | Pause | **Complete** the rep |
| Rest | Pause | **Skip rest** — go early |

Right is always "move on", so the muscle memory survives the switch between a rep and the rest after it. Swipe down on the display half — 200pt of deliberate travel — pauses and opens the control panel. Everything else — notes, settings, navigation — is unavailable until Wet Mode exits.

**Each zone takes a tap *or* a swipe, and each says so.** The original was swipe-only and failed the first person who used it: a 32pt Coral glyph over the word START reads as a button, they tapped it, and nothing happened. An affordance that looks like a button and is not one is a broken control, whatever the rationale behind it. The swipe stays — it is what works through a pouch with wet hands, and the 120pt threshold still rejects droplets — but it is the *robust* input now, not the only one. The cost is that a phantom touch can complete a rep; the answer is Previous step, which exists.

**There is a visible exit.** A back chevron, top-left, the only tappable element in the display half. Before the run starts it leaves outright; once running it pauses and asks — "N of M efforts done. What you finished is saved." → *Keep going* / *Save and exit*. The pull-down gesture remains, but an undiscoverable gesture is not an exit, and Wet Mode previously had no other.

The right-hand zone is the only Coral on the screen. It is the entire Hero allocation for this surface: the gesture the user wants to make most often gets the accent.

**The headline is the countdown, not the distance.** On a pool deck the athlete already knows the set is 100s; what they cannot know from inside the water is how long is left of this one and when the next starts. The clock runs down, hits zero, and becomes the rest without being asked, so the set carries itself and nobody taps to find out where they are.

This means every work step needs a duration, and most prescriptions do not carry one. It is derived: `100 m at 1:35/100 m` is a 95-second countdown — the same arithmetic that turns a send-off into a rest. Distance did not disappear, it moved to the line under the clock where it labels the effort (`100 m · target 1:35`) instead of competing with it. A step with nothing to derive a clock from shows distance in the headline and waits for the athlete, because a stopwatch counting up is not a target.

**The set runs itself.** `SessionRun` (AtlanCore) expands the prescription into the steps actually performed — "4 × 100m" is four efforts and the three rests between them — and holds the state machine. The view owns no rules. Consequences that matter:

- **Rest is a first-class step**, counted down and auto-advanced when it expires. A rest that needs a tap to end is a rest the athlete overruns while adjusting goggles.
- **Work auto-advances too**, and that is a setting. A countdown retiring a rep the athlete is still swimming is only acceptable because ±15s exists — and because *Advance when the clock runs out* can be turned off, which returns the surface to "only the athlete knows the wall was touched". Rests advance on their own regardless.
- **Time is wall-clock.** A suspended phone that wakes four minutes later retires every step that expired while it slept, and carries the overshoot forward rather than restarting the next rep's clock at zero.
- **Skipping is an outcome, not a failure** — the same vocabulary as `Session.State`, which has no `missed`. Skipped steps are dimmer on the progress track, never red.
- **Step-back exists.** Wet hands mis-swipe, and without an undo the athlete's only recovery is to fight the app mid-set.

**±15s, on this step only.** The release valve on auto-advance, sitting under the supporting line: the athlete is behind the target and wants the rep, or is ahead and wants the rest to end. It edits the run, never the prescription — the next rep starts from its derived figure again. Hidden before the run starts and on steps with no clock, because there is nothing to move.

### 5.4a Pace zones — the athlete's own numbers

A session arrives with a target pace attached, which is the coach's estimate of the athlete's threshold. Estimates go stale: a good block makes the athlete faster, an illness makes them slower, and in both cases every derived figure downstream — countdown, send-off, rest — is wrong until someone edits the plan. **Zones** let the athlete state their threshold once (per 100 m in the pool, per km on foot) and have everything follow from it, including the Wet Mode countdown and the target shown on session detail.

**Opt-in, and off by default.** The intensity multipliers that scale easy/tempo/VO₂max off threshold are a simple model, not a validated one — they carry the same caveat as `AdaptationEngine`, and the Settings screen says so in as many words. Defaulting them on would silently overwrite a coach's prescription with arithmetic, which is the "dashboard lied" failure in miniature. The bike returns no pace at all: it is governed by power, and a fabricated km split would be worse than nothing.

**Control panel — behind pause only.** Resume · Skip this step · Previous step · End session, as tap targets, because the athlete is stopped and looking at the screen. Skip for an *effort* lives here rather than in a zone: an accidental swipe should never be able to drop a rep, and ending a session should cost more than a flick.

### 5.4b Session summary — the tone gate

Where a run lands. The single most tempting screen in the product to congratulate, score, or scold, and it does none of the three: **no adherence percentage, no streak, no "you missed 2 reps", no comparison to last week, no red, no confetti.** Distance covered is the headline whether or not it matched the prescription. A partial session is reported in the same typeface, colour, and voice as a complete one — the headline is "Session complete" or "Session logged", both statements of fact. Skipped reps are counted, because the athlete may want to know, and named "skipped", because that is what they were.

**iOS-specific:** `isIdleTimerDisabled = true`; screen brightness raised to 1.0 on entry and restored on exit; heavy `UIImpactFeedbackGenerator` on commit (the only confirmation that survives a waterproof pouch); Live Activity mirrors set state to the Dynamic Island; watchOS companion engages Water Lock and takes the Digital Crown as the primary input.

**Accessibility:** each swipe zone also exposes an `.accessibilityAction` so VoiceOver users get the same two outcomes without the gesture.

### 5.5 Session Swapper · **Sage 60 / Hero 40 — the one deliberate voice override**

This is the product. It arrives as an **interactive notification** — the disruption reaches the user before the app does.

> **EN:** "Life happens. Want to swap tomorrow's 6 AM threshold set for a 30-minute easy aerobic on Wednesday? The week still works."
>
> **ES:** "La vida pasa así. ¿Cambiamos el set de umbral de las 6 AM de mañana por 30 minutos aeróbicos suaves el miércoles? La semana sigue funcionando."

Structure of the copy, locked: **empathy first** ("Life happens") → **action second** ("Want to swap") → **reassurance third** ("The week still works"). The Spanish is authored, not translated — an earlier literal pass mirrored the English sentence structure and lost the reassurance beat.

**Behavior:**
- One gesture commits. Swipe to accept the alternative, or "Skip today."
- **Both outcomes are legitimate.** Neither is a failure state. Both update the plan.
- The week's periodization **rebalances silently** — no math on the surface. The trade-off is acknowledged: the user loses visibility into the derivation, and is compensated with an optional `(i)` explanation, not a forced one.
- No red, no `[MISSED]` pill, no "1 day behind plan." That vocabulary is what Atlan is designed against.

The interactive notification is the single biggest native win over the documented PWA, whose own case study names constrained iOS push as an accepted cost.

### 5.6 Onboarding — four screens, two minutes · Welcome at Sage 55 / Hero 45

| Step | Screen | Design rule |
|---|---|---|
| 01 | **Language** — "Choose your language" / "Elige tu idioma", English · Español | Equal type weight, equal button shape. **No device-locale auto-pick, no flag icons, neither pre-highlighted.** Language is a choice, not a default. |
| 02 | **Welcome** — EN: *"Built for athletes with lives."* · ES: *"Hecho para quienes entrenan entre todo lo demás."* | The only surface where **Hero leads** — briefly. Coral eyebrow, warm title, hands back to Sage by the second sentence. Different sentence structure, same emotional payload: **that is what parity means.** |
| 03 | **Calibration** — 4 questions, 3 options each | "No right answers. Just calibration." No good-athlete/bad-athlete framing. Each answer tunes a real setting: autonomy, depth density, notification cadence. |
| 04 | **Tuned** — inferred settings shown back | Adaptive scheduling · On. Depth on demand · On. Notifications · Minimal. **No hidden personalization** — the user sees and can adjust what the calibration did. Closes on the first real session. |

**Bilingual parity is structural, not cosmetic:** type tokens, button heights, and spacing are language-invariant. Long Spanish strings flow to two lines; they never shrink the type. Calibration questions are authored in Spanish for Spanish users, using the same SDT framing — not run through translation memory.

---

## 6. Accessibility commitments

| Requirement | Commitment |
|---|---|
| Contrast | AA everywhere, **AAA on the high-stakes screens**. Wet Mode 16:1 verified. |
| Touch targets | **48 × 48 pt minimum** (brand standard, above Apple's 44pt) |
| Wet Mode targets | ~196 × 400 pt — ≈40× the HIG minimum |
| Tide Teal restriction | Never for text under 18pt on dark. Enforced by lint. |
| Focus / selection | 3pt Coral Spark outline, 2pt offset. Never removed. |
| Dynamic Type | To AX5 on all surfaces; Wet Mode headline shrinks rather than truncates |
| VoiceOver | Every surface; Wet Mode gestures duplicated as accessibility actions |
| Reduce Motion | Liquid and Precision both collapse to instant at the primitive level |
| Reduce Transparency | All glass → 95% opaque Abyss Navy |
| Differentiate Without Color | Color Blind Protocol: solid vs. dashed, circle vs. square, direct labels |
| Language | Person-first, ability-neutral, gender-inclusive, **non-shaming** |

---

## 7. Technical architecture

```
AtlanApp
├── AtlanDesign      (SPM) — tokens, components, motion, icons, glass
├── AtlanCore        (SPM) — models, periodization, adaptation engine, offline store
├── AtlanContent     (SPM) — voice catalog EN/ES, "Why" content + citations
└── Features
    ├── Today · Session · WhySheet
    ├── WetMode          (+ Live Activity, watchOS)
    ├── SessionSwapper   (+ interactive notifications)
    └── Onboarding
```

- **UI:** SwiftUI, `@Observable`, unidirectional state per feature
- **Storage:** SwiftData, CloudKit private DB. Offline-first is the default path, not a fallback — the pool locker room has no signal, and that is the design premise, not an edge case
- **Adaptation engine:** pure Swift, fully unit-tested. The case study is candid that a four-week sprint shipped wrong periodization math and "the dashboard lied" — the recalculation logic gets property-based tests before it gets a UI
- **Content:** "Why" entries are typed data with a required `Citation`. Missing or malformed citation = build failure
- **HealthKit:** read workouts, HR, HRV, sleep; write completed sessions. Feeds the silent recalc that the PWA architecture could only approximate

---

## 8. What the native app changes about the case study's own conclusions

Three constraints the deep-dive names as the accepted price of the PWA decision:

| PWA constraint (documented) | Native outcome |
|---|---|
| "Native gestures slightly less crisp than a true native app" | Resolved — Wet Mode swipes are native, with haptics |
| "iOS PWA push notifications constrained by Safari" | Resolved — Session Swapper commits from the lock screen |
| "HealthKit deep integration limited… recalculation logic is simpler than I'd want in a v2" | Resolved — full HealthKit; the recalc gets the data it was designed for |

That makes this build a genuine v2 story rather than a port: the three named trade-offs are retired, and the case study can be extended with what changed and what it cost instead of re-narrating the same decisions.
