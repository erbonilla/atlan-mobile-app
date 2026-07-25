# Atlan Performance — iOS App · Action Plan

**Author:** Senior iOS engineering perspective
**Source material:** `Atlan Case Study (Standalone).html`, `Atlan Case Study - Deep Dive (Standalone).html`, `Atlan Design System/` (SKILL.md, README.md, colors_and_type.css, ui_kits/web, uploads/)
**Target:** iOS 18+ (build against iOS 26 SDK), iPhone-first, watchOS companion
**Companion doc:** `ATLAN_iOS_DESIGN_SPEC.md`

---

## 0. What the source material actually commits us to

Before planning, these are the non-negotiables extracted from the documentation. Everything in the plan below serves them.

| Commitment | Source | Consequence for iOS |
|---|---|---|
| Life-interruption is the **default state**, not the exception | Deep Dive §03 reframe | Session Swapper is a first-class surface, not a settings screen |
| One-gesture commit, **notification-reachable** | Deep Dive §03, Condensed Decision 01 | Interactive notification + Live Activity — the thing the PWA *couldn't* do |
| **Silent recalculation**, no red "missed" state | Fig. 03 journey, Fig. 04 accounting | No fail-state UI vocabulary anywhere in the codebase |
| Depth on demand — "Why" is **one tap below**, never on the surface | Pillar 02, Fig. 06 | Bottom sheet architecture; citations are data, not copy |
| **Wet Mode**: gross-motor zones, 16:1 contrast, 100% offline | Pillar 01, Fig. 05 | Dedicated presentation mode + watchOS; offline-first storage |
| **ES/EN parity** — Spanish authored, not translated | Pillar 03, Fig. 07 | Two string catalogs, both first-class; no locale auto-pick |
| Dashboard = **6 elements, 1 chart, 0 pressure mechanics, 4 "Why" affordances** | Fig. 04 | Hard budget enforced in review |
| Voice ratio per surface (90/10, 95/5, 55/45, 80/20, 60/40 Sage/Hero) | §04 voice map | Copy lives in a reviewed catalog, not inline in views |
| Dark mode is the home; 48pt touch targets; Phosphor icons only; no emoji | Design System README + SKILL.md | Locked appearance, custom icon package, lint rule |

---

## Phase 0 — Decisions to close before any code (≈3 days)

These four are blocking. Each has my recommendation; all are cheap to decide and expensive to reverse.

| # | Decision | Recommendation | Why |
|---|---|---|---|
| 0.1 | **Native or PWA-wrapped?** | Full native SwiftUI | The case study's three named PWA trade-offs (crisp gestures, constrained iOS push, no HealthKit depth) are exactly the three things Wet Mode and Session Swapper need. Going native retires all three and is the strongest "what changed" beat for a v2 case study. |
| 0.2 | **Icon system** — Phosphor (brand mandate) vs SF Symbols (HIG default) | Phosphor via `PhosphorSwift`, SF Symbols only for system-owned affordances (share, back chevron in system chrome) | The brand kit forbids substituting another library. Document the exception list so the rule stays auditable. |
| 0.3 | **Backend** | Ship v1 local-only: SwiftData + CloudKit private database | No server to build, sync for free, offline-first is the default rather than a feature. Defer a real backend until the coach-messaging surface ships. |
| 0.4 | **Appearance** | Lock `.preferredColorScheme(.dark)`; light mode only for exported plan PDFs | "The ocean is the home." A user-facing light theme contradicts the design system and doubles QA surface for no documented user need. |

**Also in Phase 0:** resolve the four spec conflicts listed in §6 of this plan.

---

## Phase 1 — Design foundation (≈1 week)

**Goal:** the design system exists in Swift before any screen does.

1. **`AtlanDesign` Swift package** — ported 1:1 from `colors_and_type.css`. Colors, type roles, spacing, radii, shadows, motion curves, glass. Tokens are the *only* source of color/spacing in the app.
2. **Font pipeline.** Bundle Outfit, Montserrat (Roman + Italic) variable TTFs from `Atlan Design System/fonts/`. Acquire and bundle Lato and Roboto Mono (currently Google-Fonts-hosted in the CSS — no local files provided; this is a real gap). All four registered with Dynamic Type via `.custom(_:relativeTo:)`.
3. **Icon package.** `PhosphorSwift` wired to the canonical concept→name map in the Design System README (`Flask`, `CalendarCheck`, `Mountains`, `HeartHalf`, `SwimmingPool`, `Waves`, `PersonSimpleRun`, `Timer`, `Heartbeat`, `Path`, `TrendUp`…). Weight ladder: Regular = default UI, Bold = emphasis/close/arrows, Fill = active/selected, Thin/Light = 48–64pt pillar icons.
4. **Component kit.** `AtlanCard`, `AtlanMetricChip` (with the "i" affordance), `AtlanButton` (primary Coral / secondary Teal / outline / ghost), `AtlanBadge`, `AtlanSheet`, `AtlanGlassContainer`, `AtlanSwipeZone`, `AtlanArcChart`. Each ships with a SwiftUI Preview at every documented state.
5. **Motion primitives.** `.liquid` (0.6s, `cubic-bezier(0.25,0.46,0.45,0.94)`) and `.precision` (0.2s, `cubic-bezier(0.4,0,0.2,1)`) as two `Animation` constants. Never mixed on one element. `accessibilityReduceMotion` respected at the primitive level so no call site can forget.
6. **Voice catalog.** `Strings.xcstrings` with EN and ES entries created together, each key tagged with its surface's Sage/Hero ratio in the comment field. ES entries are authored, never machine-translated.

**Exit criteria:** a "Design System" debug screen renders every token and component in both languages, and no view file contains a literal hex value or a literal string.

---

## Phase 2 — Core surfaces (≈3 weeks)

Built in dependency order; each is a vertical slice with real data.

| Order | Surface | Voice ratio | Notes |
|---|---|---|---|
| 2.1 | **Today** (dashboard) | 80/20 | The 6-element budget from Fig. 04. Today's session card + weekly arc + 3 metric chips (Load · Consistency · Recovery), each carrying "i". |
| 2.2 | **Session detail** (Screen A) | 80/20 | Warm-up / main set / cool-down blocks, target pace, send-off. "Start session" is the only Coral element. |
| 2.3 | **"Why" sheet** (Screen B) | **95/5** | Bottom sheet at `.medium`/`.large` detents, underlying context stays visible. Mechanism → prescription → citation. Zero motivational copy. |
| 2.4 | **Wet Mode** | **90/10** | Auto-activates on swim-session start. Two swipe zones, 16:1 contrast, offline pill always visible, idle timer disabled, brightness boosted. |
| 2.5 | **Session Swapper** | **60/40** | Interactive notification → swipe to accept alternative, or "Skip today". Both outcomes update the plan; neither is a failure. Silent weekly recalc. |
| 2.6 | **Onboarding** (4 steps) | 55/45 on Welcome | Language → Welcome → Calibration → Tuned. No locale auto-pick, no default highlighted, calibration results shown back to the user. |

**Exit criteria:** the "meeting ran late" scenario runs end-to-end on device, offline, in both languages.

---

## Phase 3 — iOS platform leverage (≈2 weeks)

This is where native earns its keep versus the documented PWA.

- **Interactive notifications** for Session Swapper — accept/skip from the lock screen without opening the app. *Directly retires the PWA's named iOS push constraint.*
- **Live Activity + Dynamic Island** for an active session: current set, elapsed, target pace. Glanceable at the wall.
- **WidgetKit** — "Today's session" home-screen and Lock Screen widgets. The morning glance, without launching.
- **App Intents / Siri** — "Start my swim", "Swap today's session", "What's today?"
- **HealthKit** read/write (workouts, HR, HRV, sleep) — *retires the second named PWA constraint*; makes the silent recalc smarter than the case study's v1 admits it can be.
- **watchOS companion** — the honest answer to wet hands. Water Lock, Digital Crown, haptic set completion. Wet Mode on the phone stays for pouch-in-pocket users.
- **SwiftData + CloudKit** offline sync with conflict resolution favoring the device that recorded the session.

---

## Phase 4 — Accessibility, localization, hardening (≈1.5 weeks)

- Contrast audit against measured values (see §6 — the published 11.8:1 figure needs re-verification).
- VoiceOver pass on every surface; Wet Mode swipe zones exposed as `.accessibilityAction`s, not just gestures.
- Dynamic Type to AX5 on all non-Wet-Mode surfaces; Wet Mode headline auto-shrinks rather than truncates.
- Reduced Motion, Reduced Transparency (glass → 95% opaque fallback), Increase Contrast, Bold Text, Differentiate Without Color (charts already carry solid/dashed + shape per the Color Blind Protocol).
- ES review by a native Spanish copywriter — the case study names this as an open gap in §"What I'd do differently".
- Pseudo-localization to catch fixed-width assumptions; ES strings must flow to two lines, never shrink type.

---

## Phase 5 — Validation and release (≈2 weeks + ongoing)

Sequenced by empirical cost, mirroring the case study's own five-stage roadmap:

1. Closed TestFlight, 5–8 Optimizer-demographic participants, 2 weeks.
2. **Wet Mode in-environment study** — real pool deck, wet hands, sun glare, phone in pouch. Time-to-completion across 5 consecutive sets; error rate. Falsification: mean delta < 40% or error rates equalize.
3. 90-day adherence cohort (the expensive one) — pre-registered, 30–50/arm, primary metric weeks 7–12.
4. Bilingual sub-analysis from stage 3 data.
5. SME audit of every "Why" citation before the science claims ship publicly.

**App Store:** the honesty posture from the case study should survive contact with marketing. No adherence claims on the product page until stage 3 returns.

---

## 6. Spec conflicts found in the source material — resolve in Phase 0

These are genuine inconsistencies between the documents and the iOS platform. Each needs a call.

**6.1 — Wet Mode touch zones don't fit an iPhone as written.**
Fig. 05 specifies `320 × 360 px` swipe zones *and* "each occupies a quarter of the screen." Two 320pt-wide zones side by side need 640pt; an iPhone 17 is 393pt wide. **Recommendation:** keep the *property* (≥25× the HIG minimum), restate the *number* for the platform — each zone ≈ `196 × 400 pt` on a 393 × 852 pt device, which is ~40× the 44 × 44 pt HIG minimum and still exceeds the documented claim. Update the case study figure caption so the two artifacts agree.

**6.2 — The published contrast ratio doesn't reproduce.**
The case study claims **11.8:1** for "Abyss on Foam". Computing WCAG 2.x relative luminance for `#0B2A3C` on `#ECF7F8` gives **13.6:1**; Foam on `#0F3A50` (`--bg-2`) gives **11.0:1**. The Wet Mode claim checks out exactly: Foam on `#061a26` = **16.0:1**. **Recommendation:** re-verify and correct the figure — it's a portfolio claim carrying real weight, and it currently under-reports the app's actual performance.

**6.3 — `#061a26` (Abyss Deep) is used but not tokenized.**
It appears in the case study's Wet Mode and outcome tiles but is absent from `colors_and_type.css`. **Recommendation:** add `--color-abyss-deep: #061a26` to the CSS and `abyssDeep` to the Swift token layer so both systems agree.

**6.4 — "No unicode arrows" vs. the CTAs.**
SKILL.md forbids unicode arrows and stars; the case study CTAs read "Start session →", "Begin →". **Recommendation:** on iOS, render these as a Phosphor `CaretRight` / `ArrowRight` glyph in the button, not a text arrow. Preserves the visual, honors the rule, and gives VoiceOver a clean label.

**Also flagged, non-blocking:** Lato and Roboto Mono ship from Google Fonts in the CSS with no local files — an iOS app must bundle them, so the licensed files need to land in `Atlan Design System/fonts/`.

---

## 7. Timeline

| Phase | Duration | Cumulative |
|---|---|---|
| 0 · Decisions + conflict resolution | 3 days | 3d |
| 1 · Design foundation | 1 week | ~1.5w |
| 2 · Core surfaces | 3 weeks | ~4.5w |
| 3 · Platform leverage | 2 weeks | ~6.5w |
| 4 · A11y + localization | 1.5 weeks | ~8w |
| 5 · Validation + release prep | 2 weeks | ~10w |

Ten weeks to a validated TestFlight — the same duration the case study reports for the original concept, which is a reasonable sanity check rather than a coincidence.

---

## 8. Definition of done — the review gate

A surface ships only when all of these hold:

- [ ] Zero literal hex values, zero literal spacing numbers, zero inline user-facing strings
- [ ] EN and ES both authored; ES flows to two lines rather than shrinking
- [ ] Every interactive element ≥ 48 × 48 pt
- [ ] Focus/selection state uses the 3pt Coral outline with 2pt offset
- [ ] Coral appears **only** on the primary action — one per screen, at most
- [ ] Tide Teal is not used for text under 18pt on a dark background
- [ ] One motion personality per element — Liquid *or* Precision, never both
- [ ] No emoji, no unicode symbols as icons, no hand-drawn SVG icons
- [ ] No fail-state vocabulary: no red "missed", no streaks, no peer ranking, no goal-completion bars
- [ ] Surface's Sage/Hero voice ratio recorded in the string catalog and reviewed
- [ ] VoiceOver, Dynamic Type, Reduced Motion, Reduced Transparency all verified
- [ ] Every "Why" sheet carries a real citation — author, year, page range
