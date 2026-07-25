# Atlan Performance — Web UI Kit

A high-fidelity recreation of the Atlan Performance web product, demonstrating both **marketing** and **athlete dashboard** surfaces in a single click-through prototype.

## What's here

| File | Purpose |
|---|---|
| `index.html` | Loads React + Babel and mounts the kit. Open this. |
| `styles.css` | All component CSS — extends `../../colors_and_type.css`. |
| `Icons.jsx` | Inline-SVG recreations of Phosphor icons (the canonical Atlan icon set). |
| `Marketing.jsx` | `Header`, `Hero`, `Pillars`, `Programs`, `Quote`, `Footer`. |
| `Dashboard.jsx` | `Sidebar`, `MetricGrid`, `PaceChart`, `Schedule`, `CoachFeedback`. |
| `App.jsx` | Surface switcher (Marketing / Dashboard) + page layout. |

## How to use

Open `index.html` directly. The toggle in the top-right swaps between **Marketing** (homepage flow) and **Dashboard** (signed-in athlete view).

Both views share the same tokens defined in `../../colors_and_type.css` and the same Atlan visual rules:

- Dark mode default — Abyss Navy canvas
- Coral Spark primary CTAs, Tide Teal secondary
- Montserrat uppercase headings, Lato body, Roboto Mono for metrics
- "The Currents" pattern + radial wash on the hero
- Glassmorphism on the header, hero floaters, and pillar cards
- 2:15/100m, 148 bpm, 8% faster — the voice you see in copy is the Atlan voice: data first, encouragement second

## What's a recreation vs. a copy

**No live Figma or codebase was provided to mirror 1:1.** The visuals here are a faithful interpretation of the documented Atlan design language (brand kit, style guide, CSS variables, glassmorphism + icon docs). Where a screen choice could go several ways, I chose the most opinionated, brand-on path.

Icons are **inline-SVG recreations** of Phosphor (regular weight) so the kit is self-contained. In production, swap to `@phosphor-icons/react` per the iconography docs — names match.

Imagery is **placeholder gradients** that gesture at the "Morning Light" aesthetic — sunrise ocean, pool, golden hour. Real photography from the central brand drive should be dropped in for shipping.

## Components — quick map

### Marketing
- **Header** — sticky glass-strong nav, 72px tall, language + theme toggles, primary CTA in the corner.
- **Hero** — split layout, accent eyebrow, display headline with coral accent, hero metric floaters in glass.
- **Pillars** — four glass cards, 56px icon chips in soft-teal, hover lift.
- **Programs** — three image-topped cards (placeholder gradients), pill tag, mono metadata footer.
- **Quote** — full-width testimonial panel with radial wash and gradient avatar.
- **Footer** — 4-column with brand block + sign-off in the bottom bar.

### Dashboard
- **Sidebar** — 240px fixed dark sidebar, sectioned nav, active-state with left accent bar, athlete chip at bottom.
- **MetricGrid** — four data cards with teal left stripe, Roboto Mono values, delta in teal/coral.
- **PaceChart** — line + threshold chart following the Color-Blind Protocol (solid teal + dashed coral, dot markers).
- **Schedule** — weekly session list with day chips, status pills (Done/Next/Open), tabs.
- **CoachFeedback** — voice exemplar: data → action → sign-off ("Let's push.").

## Known gaps

- Settings / profile flows not built.
- Mobile nav drawer not built (the header collapses but no drawer).
- Auth screens not built.
- Charts use placeholder data; no real timeseries hookup.
