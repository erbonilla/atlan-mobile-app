# Atlan Performance — Design System

A design system for **Atlan Performance**, a science-engineered coaching brand for endurance athletes — swim, open water, triathlon, running. The visual language is "Liquid Precision": calm, ocean-inspired aesthetic with sharp, data-driven UI moments.

> "Science-engineered coaching, born from the ocean."
> Sage (70%) + Hero (30%) — the expert guide with the data **and** the push.

---

## Brand at a glance

| | |
|---|---|
| **Purpose** | Relentlessly maximize human endurance potential through scientific mastery and unwavering guidance. |
| **Archetypes** | Sage + Hero (primary), Ruler (secondary) |
| **Philosophy** | "Liquid Precision" — organic + mechanical |
| **Mood** | "The Morning Light" — calm, focused, powerful (never *suffer porn*) |
| **Default UI** | **Dark mode** (Abyss Navy + Foam) |
| **Pillars** | Scientific Integrity · Structured Discipline · Resilience · Athlete-Centric |

Sub-brands (branded house — all use the master mark): *Swim Masters · Juniors · Open Water · Running · Triathlon*.

---

## Sources

This system was built from materials provided directly by the brand owner. **No live Figma or codebase was attached** — assets, rules and component definitions were lifted verbatim from these documents:

| File | What it gave us |
|---|---|
| `uploads/Atlan_Brand_Kit_v2.0.md` | Strategic foundation, voice, full visual identity spec |
| `uploads/Atlan_Performance_Style_Guide_v1.0.md` | Implementation-focused style guide |
| `uploads/atlan_css_variables_&_design_system.md` | Production CSS variables + component classes |
| `uploads/Atlan_Glassmorphism_Icons.md` | Glassmorphism system + Phosphor icon mapping |
| `uploads/COMPONENT_QUICK_REFERENCE.md` | Component class catalog |
| `uploads/Atlan_Performance_2025_Strategic_Brand_Kit_Blueprint.md` | Strategic blueprint |
| `uploads/atlan_logo*.{svg,png}` | Primary logo files |
| `uploads/Brand Colors.png` | Palette swatches |

Central asset repository (per brand kit, **not** auto-accessible): `https://drive.google.com/atlan-brand`

Brand owner contact: Edgar Bonilla — `erbonilla@outlook.com`

---

## Index — what's in this folder

```
/
├── README.md                 ← you are here
├── SKILL.md                  ← Claude Skill entry point
├── colors_and_type.css       ← all design tokens (CSS vars) + base type roles
├── assets/                   ← logos and brand imagery (drop more in here)
│   ├── atlan_logo.png            primary mark (color, transparent)
│   ├── atlan_logo_bk.{png,svg}   black mark
│   └── brand_colors.png          swatches reference
├── preview/                  ← Design System tab cards (700×~150 specimens)
├── ui_kits/
│   └── web/                  ← Web UI kit (marketing + dashboard surfaces)
│       ├── README.md
│       ├── index.html        interactive demo
│       └── *.jsx             modular components
└── uploads/                  ← original brand documents (kept for reference)
```

---

## CONTENT FUNDAMENTALS

### Voice character
**Analytic + Motivational**, in that order. Acknowledge data first; then provide encouragement to act on it. Every voice unit lands ~**70% Sage** (measured, expert) and ~**30% Hero** (motivating, triumphant). A whisper of **Ruler** (~10% of the time) gives structure to mandates and protocols.

### Tone by context

| Context | Tone | Example |
|---|---|---|
| Data feedback | Analytical, precise | *"Your swim pace improved 8% this week — 2:15/100m vs. 2:27 baseline."* |
| Encouragement | Warm, supportive | *"The data shows you're ready for threshold work. Let's push."* |
| Correction | Firm, kind | *"Your catch is slipping late in sets. Focus on early vertical forearm."* |
| Celebration | Proud, team-first | *"Relentless forward motion. You earned this."* |
| Recovery / missed | Empathetic | *"Life happens — the important thing is you're back today."* |

### Casing & punctuation
- **UPPERCASE** for headings, eyebrows, button text, navigation links — "Team Bold" aesthetic.
- **Sentence case** for body, descriptions, captions.
- **lowercase** **only** in the logo wordmark (`atlan`) — never elsewhere.
- Hyphenated em-dash thoughts are OK ("Life happens — you're back").
- No exclamation chains. One `!` max, sparingly. ("¡COMIENZA HOY!" / "GET STARTED TODAY!" are the rare ALL-CAPS CTA exception.)

### Person & framing
- **"You" — not "we" — when speaking *to* the athlete.** *("You improved 8%.")*
- **"We" when speaking as the coach.** *("We don't guess; we measure.")*
- Active voice always. *"You improved"* not *"An improvement was observed."*
- Person-first: *"Athlete with an injury"*, not *"Injured athlete."*

### Standard phrases (locked)
| | EN | ES |
|---|---|---|
| Sign-off | "Relentless forward motion." | "Movimiento hacia adelante, siempre." |
| Primary CTA | "GET STARTED TODAY!" | "¡COMIENZA HOY!" |
| Header CTA | "GET STARTED" | "COMENZAR" |
| Secondary CTA | "Learn more" | "Saber más" |
| Newsletter | "Join the Squad" | "Únete al Equipo" |
| Encouragement | "Let's push." | "Vamos a exigirte." |

### Do / Don't
- ✅ Lead with a metric, end with an action.
- ✅ Acknowledge real-world context ("Life happens").
- ✅ Bilingual where the audience is Latin American — English first, Spanish parity.
- ❌ No shaming ("Another missed session…?"). Off-brand.
- ❌ No pure hype ("CRUSH IT! GRIND! NO PAIN NO GAIN!"). Off-brand.
- ❌ No pure jargon ("Anaerobic capacity sub-optimal vs. projected VO2max."). Off-brand.
- ❌ **No emoji** in product UI. (Social posts are a separate channel — even there, sparing and intentional.) Unicode chars are used as icons **never** — Phosphor only.

### Vibe
Confident, measured, warm. Imagine a calm coach at sunrise on a pool deck with a clipboard of numbers — and a smile.

---

## VISUAL FOUNDATIONS

### Color
Four LOCKED colors. Everything else is derived.

| Token | Hex | Role |
|---|---|---|
| **Abyss Navy** | `#0B2A3C` | Primary background (dark mode), authoritative text |
| **Tide Teal** | `#0E8A9A` | Accent, data lines, secondary CTA, focus rings |
| **Coral Spark** | `#FF6A3D` | **Primary CTA**, alerts, thresholds, focus outline |
| **Foam** | `#ECF7F8` | Light background, dark-mode text |

Dark mode is **default** for digital — the ocean is the home. Light mode exists for print/PDF and on-request light surfaces (training plan bodies).

⚠️ Hard rule: **Tide Teal is never used for body text under 18px** on dark backgrounds (fails WCAG AA at 3.8:1). Use Foam for body text.

### Typography
A four-family stack with strict role separation.

| Family | Role | When |
|---|---|---|
| **Outfit** (700/800) | Logo wordmark only | Never as body or heading |
| **Montserrat** (600/700/800) | Headings, buttons, eyebrows, nav | All-caps, tight tracking (-0.02em) |
| **Lato** (300/400/700) | Body, UI labels, form inputs | Default reading face |
| **Roboto Mono** (400/500) | Metrics, timestamps, axis labels | Tabular numerics |

Headings are **always uppercase** ("Team Bold"). Body is sentence case.

Type scale uses `clamp()` for fluid sizing — see `colors_and_type.css`.

### Spacing
8pt base. Tokens: `--space-xs 8 · sm 16 · md 24 · lg 32 · xl 48 · 2xl 64 · 3xl 96`. Sections breathe — `--space-3xl` between major blocks on desktop.

### Radii
Modest, modern. `--radius-sm 4 · md 8 · lg 16 · xl 24 · full 9999`. Cards are usually `lg` (16px). Pills/badges are `full`. Buttons are `md` (8px).

### Shadows / elevation
Two parallel systems:

- **Light surfaces:** ascending soft drop shadows (`sm → md → lg`) with low alpha.
- **Dark surfaces:** softer shadows plus **teal-glow** highlights (`--shadow-glow-teal`) to suggest a luminous ocean underbelly. Hover states often add `--shadow-glow-coral` on primary actions.
- Cards layered on dark mode get an **inset top highlight** (`inset 0 1px 0 rgba(236,247,248,0.10)`) — the "glass" lip.

### Borders
Hairlines are tinted, never neutral gray. `--hairline: rgba(14,138,154,0.20)` on dark; `rgba(11,42,60,0.12)` on light. Stronger variant for input focus and emphasis. Card borders are 1px, always.

### Backgrounds
1. **Solid Abyss Navy** — default canvas, dark mode.
2. **"The Currents" pattern** — repeating-linear-gradient at 5% teal opacity, 45° (linear) or organic radial — adds barely-there topography. Use behind heroes and on hero cards.
3. **"Morning Light" photography** — full-bleed images of athletes in pools and open water at golden hour. Warm skin tones, enhanced teals/blues, high clarity. Not stock-photo fitness models.
4. **Glassmorphism** — translucent Abyss Navy at 70-85% + 12-24px blur for cards, nav, modals.

### Imagery direction
- ✅ Underwater shots with sun rays, athletes mid-stroke focused, post-workout community.
- ✅ Warm sunrise, clean horizons, blue water dominant.
- ❌ Red faces, grimacing, dark moody gym lighting, generic posed stock fitness.

### Glassmorphism (signature treatment)
Variants in tokens:
- `--glass-bg` 70% Abyss Navy + `--blur-lg` (16px) — **primary** (cards, modals).
- `--glass-bg-subtle` 50% + `--blur-md` (12px) — dropdowns, tooltips.
- `--glass-bg-strong` 85% + `--blur-xl` (24px) — nav, overlays.
- `--glass-bg-accent` 25% Tide Teal + `--blur-md` — CTAs, highlights.

Always pair glass with the inset top highlight. Provide a 95% opacity fallback for browsers without `backdrop-filter`.

### Motion — "Liquid Precision"
Two motion personalities, never mixed in one element:

| Layer | Token | Purpose | Where |
|---|---|---|---|
| **Liquid** | `0.6s cubic-bezier(0.25, 0.46, 0.45, 0.94)` | Organic, flowing | Hero fades, page transitions, card hover lifts, nav slides |
| **Precision** | `0.2s cubic-bezier(0.4, 0, 0.2, 1)` | Mechanical, snappy | Button clicks, form validation, metric counters, data updates |
| Hover | `0.3s ease-out transform` | Quick feedback | Card lift, icon scale |

No bouncing. No springs that overshoot. Easings are smooth.
Always respect `prefers-reduced-motion`.

### Hover / press states
- **Buttons (primary):** background → `Coral Dark`, `translateY(-2px)`, shadow grows (`md → lg`). Active state returns to translate(0) and shrinks shadow back to `sm`.
- **Buttons (secondary):** background → `Teal Dark`, same lift pattern.
- **Cards:** `translateY(-4px)` + shadow grows. Liquid timing.
- **Nav links:** background pill fills with `rgba(14,138,154,0.10)` (no underline).
- **Ghost / icon buttons:** background fills with 5-10% foam tint.
- Press = return-to-rest, never sub-zero scale (no `scale(0.95)` clicky look). Buttons stay rectangular and "land."

### Focus state
**3px Coral Spark outline with 2px offset** — every interactive element. Never removed. `:focus-visible` only (not `:focus`).

### Transparency & blur
- Used **with intent**, never as decoration alone. Glass = a deliberate metaphor for water.
- Body text on glass requires ≥70% bg opacity + Foam color (4.5:1 minimum).
- Drop blur down on mobile (16 → 12px) and remove entirely under reduced-motion.

### Layout rules
- Container max: **1280px**, centered. Side gutters `--space-md` on mobile, `--space-lg`+ on desktop.
- 12-col grid implied; primarily flex/grid + `gap`.
- Section vertical rhythm: `--space-2xl` mobile → `--space-3xl` desktop.
- Nav is sticky, glass-strong (85% bg, 24px blur), 64-72px tall.
- Touch targets: **48×48 minimum**, always.

### Color vibe of imagery
**Cool-leaning warm** — blue/teal water dominant, warm skin and sunrise highlights. Slight grain acceptable for editorial moments. **No B&W** except in monochrome partner co-branding.

### Card anatomy
- Background: `--bg-2` (dark) or `--color-white` (light) — or `--glass-bg` for glass.
- Border: 1px `--hairline`.
- Radius: `--radius-lg` (16px).
- Shadow: `--shadow-md` rest → `--shadow-lg` hover.
- Padding: `--space-lg` (32px).
- Optional: 4px left accent stripe in Tide Teal for **data** cards (`.card-data-dark`).

---

## ICONOGRAPHY

Atlan uses **Phosphor Icons** (`@phosphor-icons/react` v2+, MIT licensed) as the canonical icon system. It was chosen because the rounded forms echo the Outfit wordmark and the 6 weights (thin → fill) align perfectly with the Liquid → Precision motion spectrum.

### Where icons live
- **No bundled icon font / SVG sprite shipped with the brand assets.** Icons come from the Phosphor CDN/npm package at runtime.
- This project uses Phosphor's React CDN build (`https://unpkg.com/@phosphor-icons/react`). All UI kit components reference Phosphor by name.
- **Logo SVGs** live in `assets/` — these are the only hand-crafted brand vectors.

### Weights & meaning

| Weight | Stroke | Use |
|---|---|---|
| Thin / Light | 1–1.5px | Decorative, large pillar/feature icons (the *Liquid* end) |
| **Regular** | 2px | Default UI — nav, inline, buttons |
| Bold | 2.5px | Emphasis, mobile menu, close (X), arrows |
| **Fill** | solid | Active/selected states, success (the *Precision* end) |
| Duotone | 2-color | Reserved — feature highlights only |

### Sizes
| Context | Size |
|---|---|
| Inline with text | 16px |
| Standard UI | 24px |
| Feature card | 32px |
| Pillar / hero | 48–64px |

### Canonical mapping (must use these)

| Concept | Phosphor name | Notes |
|---|---|---|
| Scientific Integrity | `Flask` (or `Atom`) | Pillar icon |
| Structured Discipline | `CalendarCheck` (or `GridFour`) | Pillar icon |
| Resilience | `Mountains` (or `Waves`) | Pillar icon |
| Athlete-Centric | `HeartHalf` (or `UserFocus`) | Pillar icon |
| Pool / Swim | `SwimmingPool` | |
| Open Water | `Waves` | |
| Run | `PersonSimpleRun` | |
| Cycle | `Bicycle` | |
| Triathlon | `Medal` | |
| Pace / Time | `Timer` | |
| Heart rate | `Heartbeat` | |
| Distance | `Path` | |
| Trend / progress | `TrendUp` | Bold weight |
| Home | `House` | |
| Menu | `List` (bold) | |
| Close | `X` (bold) | |
| Light mode | `Sun` | |
| Dark mode | `Moon` | |
| Language | `Globe` | |
| Success | `CheckCircle` (fill) | |
| Warning | `Warning` (bold) | |
| Play | `Play` (fill) | |
| Caret / next | `CaretRight` | |
| External link | `ArrowSquareOut` | |

### Rules
- **No emoji** in product UI. Ever.
- **No unicode symbols** as icons (no ✓, ★, →). Use Phosphor.
- **No hand-rolled SVG icons** outside the official logo set in `assets/`.
- Icons inherit `currentColor` by default; tint with `--accent-2` (Tide Teal) for inert decorative use, `--accent` (Coral Spark) for action/alert, `--fg-1` (Foam) otherwise.
- If a Phosphor name listed here doesn't match a need, prefer the closest Phosphor match — **don't substitute another library**.

### Logo assets in `assets/`
- `atlan_logo.png` — full-color primary mark (Coral wordmark + Teal wave, transparent bg). Use on Abyss Navy or photography.
- `atlan_logo_bk.png` / `atlan_logo_bk.svg` — black mark, for monotone print/embroidery.
- `brand_colors.png` — palette swatches reference.

> **Missing:** white / Foam-tinted variant of the wordmark for use on Coral fills. Falls back to the color version. Flagged below.

---

## Font note

**Outfit, Montserrat (Roman + Italic)** ship as self-hosted variable `.ttf` files in `fonts/` — wired via `@font-face` in `colors_and_type.css`. **Lato** and **Roboto Mono** load from Google Fonts (no files were provided; the families are open-licensed so no substitution was needed).

If you want Lato and Roboto Mono self-hosted too, drop the licensed `.woff2` / `.ttf` files into `fonts/` and I'll wire them up the same way.

---

## CAVEATS & open questions

See the bottom of this README and the closing message — TL;DR there's **no live codebase or Figma**, so the UI kit is a faithful rendering of the documented design language rather than a 1:1 copy of a shipping product.

---

## Revision
- v1.0 — December 2025 (original brand kit)
- v2.0 — December 2025 (this design-system port)
