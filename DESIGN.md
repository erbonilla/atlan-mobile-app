---
name: Atlan
description: A quiet, moment-first endurance interface that keeps rationale close and action singular.
colors:
  abyss-navy: "#0B2A3C"
  abyss-deep: "#061A26"
  abyss-light: "#0F3A50"
  foam: "#ECF7F8"
  tide-teal: "#0E8A9A"
  tide-teal-readable: "#3FB6C4"
  tide-teal-dark: "#0A6B78"
  focus-aqua: "#6FD3DE"
  coral-spark: "#FF6A3D"
  coral-dark: "#E0552D"
typography:
  wordmark:
    fontFamily: "Outfit, sans-serif"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: 1
    letterSpacing: "normal"
  display:
    fontFamily: "Montserrat, sans-serif"
    fontSize: "56px"
    fontWeight: 800
    lineHeight: 1.2
    letterSpacing: "-0.02em"
  headline:
    fontFamily: "Montserrat, sans-serif"
    fontSize: "32px"
    fontWeight: 800
    lineHeight: 1.2
    letterSpacing: "-0.02em"
  title:
    fontFamily: "Montserrat, sans-serif"
    fontSize: "24px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "-0.02em"
  body:
    fontFamily: "Lato, sans-serif"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "normal"
  label:
    fontFamily: "Montserrat, sans-serif"
    fontSize: "12px"
    fontWeight: 700
    lineHeight: 1.3
    letterSpacing: "0.08em"
  data:
    fontFamily: "Roboto Mono, ui-monospace, monospace"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "normal"
rounded:
  sm: "4px"
  md: "8px"
  lg: "16px"
  xl: "24px"
  full: "9999px"
spacing:
  xs: "8px"
  sm: "16px"
  md: "24px"
  lg: "32px"
  xl: "48px"
  xxl: "64px"
  xxxl: "96px"
components:
  button-primary:
    backgroundColor: "{colors.coral-spark}"
    textColor: "{colors.abyss-navy}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    padding: "0 24px"
    height: "48px"
  button-secondary:
    backgroundColor: "{colors.tide-teal-dark}"
    textColor: "{colors.foam}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    padding: "0 24px"
    height: "48px"
  card-glass:
    backgroundColor: "rgba(15, 58, 80, 0.62)"
    textColor: "{colors.foam}"
    rounded: "{rounded.lg}"
    padding: "24px"
  navigation-tab:
    backgroundColor: "rgba(11, 42, 60, 0.97)"
    textColor: "{colors.foam}"
    typography: "{typography.label}"
    height: "48px"
  button-primary-web-preview:
    backgroundColor: "{colors.coral-spark}"
    textColor: "{colors.abyss-navy}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    padding: "0 20px"
    height: "56px"
---

# Design System: Atlan

## Overview

**Creative North Star: "The Quiet Current"**

Atlan is an ocean-dark, moment-first product world: the interface stays calm while the athlete reads the day, understands the prescription, and takes one useful action. Abyss Navy carries the environment, Foam carries meaning, Tide Teal reports state, and Coral Spark appears only when the interface asks for a productive commitment. The effect is measured and legible rather than competitive, celebratory, or dashboard-dense.

This document has two scopes. **Global Atlan** rules govern the native app and any faithful adaptation: palette roles, font roles, the 8-point rhythm, accessible pairings, disciplined glass, four-root navigation, and action hierarchy. **Web preview only** rules describe the browser preview station in `web-preview`: its desktop shortcut rail, phone-scale shell, responsive collapse, and sample-data disclosures. Preview composition must never be copied back into SwiftUI as product navigation.

**Key Characteristics:**

- Ocean-dark canvases with restrained tonal layering
- Four fonts with strict, non-interchangeable jobs
- Tide Teal for state and provenance; Coral Spark for one productive action
- Rounded, hairline-defined surfaces instead of dense dashboard chrome
- A calm app shell that yields to high-contrast Wet Mode when the session starts
- Explicit separation between illustrative preview data and live product state

## Colors

The palette is compact and semantic: one dark ocean family, one state family, one action color, and one light foreground family.

### Primary

- **Coral Spark** (`#FF6A3D`): The productive primary action, the current Wet Mode segment, and rare action emphasis. Pair it with Abyss Navy text.
- **Coral Dark** (`#E0552D`): A derived legacy action shade. Do not use it behind normal-size Abyss Navy text; the shipped primary pairing keeps Coral Spark and changes elevation or displacement for feedback.

### Secondary

- **Tide Teal** (`#0E8A9A`): State, chart lines, selected marks, completion marks, and teal-tinted hairlines.
- **Readable Tide** (`#3FB6C4`): Small labels and links on dark surfaces where base Tide Teal is not sufficiently legible.
- **Tide Teal Dark** (`#0A6B78`): Secondary filled controls with Foam foreground.
- **Focus Aqua** (`#6FD3DE`): The browser focus outline and dark-surface hover link color.

### Neutral

- **Abyss Navy** (`#0B2A3C`): The product canvas and foreground on Coral Spark.
- **Abyss Deep** (`#061A26`): Wet Mode and the browser preview station outside the device. It is a high-contrast or framing surface, not a replacement for the product canvas.
- **Abyss Light** (`#0F3A50`): Raised surfaces and disabled-control backgrounds.
- **Foam** (`#ECF7F8`): Primary text on dark surfaces. Secondary and muted text use reduced Foam opacity only after contrast is checked at the actual size and background.

### Named Rules

**The One Coral Action Rule.** Show at most one Coral productive action on a screen; Coral is not decoration, status wallpaper, or a second CTA color.

**The Teal Means State Rule.** Use Tide Teal for state, selection, provenance, charts, and borders; use Readable Tide or Foam for small text on dark surfaces.

**The Ocean Is Home Rule.** The product surface is dark. Light mode exists for native export, not as an alternate browser-preview theme.

## Typography

**Display Font:** Montserrat (with sans-serif fallback)  
**Body Font:** Lato (with sans-serif fallback)  
**Label/Mono Font:** Montserrat for navigation and control labels; Roboto Mono for measurements  
**Wordmark Font:** Outfit, restricted to the lowercase `atlan` wordmark

**Character:** The pairing separates guidance from action without ornament. Montserrat gives headings and controls a disciplined athletic edge, Lato keeps explanations quiet and readable, and Roboto Mono makes timing and distance scan instantly.

### Hierarchy

- **Display** (800, `56px`, 1.2): Rare large product statements and high-impact session moments; uppercase when used as a heading.
- **Headline** (800, `32px`, 1.2): Top-level screen titles; uppercase with tight tracking.
- **Title** (700, `24px`, 1.2): Sheet titles and section-leading headings; uppercase with tight tracking.
- **Body** (400, `16px`, 1.5): Explanations, messages, and supporting interface copy. Lato Light may extend longer narrative copy to a 1.7 line height.
- **Label** (700, `12px`, 0.08em): Eyebrows, navigation, and button labels; uppercase. Future functional labels should not be introduced below `11px`.
- **Data** (400–500, `14px` base): Measurements, timestamps, durations, pace, and countdowns; use tabular numerals and scale upward for the primary metric.
- **Wordmark** (700, `22px`, 1): Lowercase `atlan` only. Outfit does not enter headings or body copy.

### Named Rules

**The Four Jobs Rule.** Outfit is the wordmark, Montserrat is heading and action, Lato is reading, and Roboto Mono is measurement; never swap their roles for variety.

**The Metric Stays Numeric Rule.** Distances, pace, time, and countdowns use Roboto Mono with tabular numerals so state changes do not shift the layout.

## Layout

Global Atlan layout follows an 8-point rhythm with a 48px minimum interactive target. The phone experience is moment-first: Home, Plan, History, and Settings are the only roots; detail views push or cover, rationale appears in a sheet, and Wet Mode takes over the full surface. Cards use 24px internal padding at standard density, while compact list rows preserve the 48px target floor.

The browser preview adds a composition layer without changing that information architecture. Above `760px`, a sticky rail between 248px and 312px wide holds preview shortcuts, language/replay controls, and provenance; a 402px phone-scale app remains the visual authority in the adjacent stage. The rail is browser-only navigation around the artifact, never a fifth Atlan root and never an analytics sidebar.

At `760px` and below, the rail and device frame disappear and the app fills the viewport. A persistent 25px strip states that the surface is an interactive preview using sample data. At short desktop heights below `780px`, the device narrows to 370px and uses a tighter stage; this is preview accommodation, not a native device token.

**The Artifact Leads Rule.** The working app occupies the first viewport at phone scale; browser explanation stays narrow, secondary, and outside the app shell.

**The Disclosure Travels Rule.** Desktop provenance lives in the rail; mobile provenance moves into the app frame when that rail disappears.

## Elevation & Depth

Atlan uses a hybrid of dark tonal layering, translucent surfaces, teal-tinted hairlines, and soft structural shadow. In the native system, standard glass is 70% Abyss Navy with 16pt blur, subtle glass is 50% with 12pt blur, and strong navigation glass is 85% with 24pt blur; Reduce Transparency resolves them to a 95% opaque tint. The browser preview preserves the material character with translucent Abyss Light layers and borders but does not claim native blur where `backdrop-filter` is absent.

### Shadow Vocabulary

- **Low** (`0 1px 2px rgba(0,0,0,0.05)`): Quiet separation and pressed-state feedback.
- **Medium** (`0 4px 12px rgba(0,0,0,0.12)`): Pressable controls and ordinary raised surfaces.
- **Large** (`0 12px 32px rgba(0,0,0,0.20)`): Modal or high-priority separation.
- **Preview card** (`0 12px 30px rgba(3,18,27,0.16)`): Browser-only surface separation inside the phone shell.
- **Preview device** (`0 30px 90px rgba(0,0,0,0.44)`): Browser-only physical framing; remove it with the device shell on mobile.

### Named Rules

**The Glass Must Explain Water Rule.** Translucency belongs on cards, sheets, and navigation where layering is functional; it is not a decorative glaze for every container.

**The Tonal First Rule.** Establish depth with Abyss tones and hairlines before adding shadow; accent-colored glow is not the default elevation language of the shipped preview.

## Shapes

Global shape roles use 4px for fine geometry, 8px for buttons and fields, 16px for cards, 24px for sheets, and a full radius only for pills, badges, circular controls, and compact state indicators. Borders are one-pixel, teal-tinted hairlines; they define structure without turning the interface into a grid.

The browser-only device shell uses a 48px outer radius and an 8px dark bezel to establish phone scale on desktop. That silhouette disappears entirely below the mobile breakpoint. Intermediate 10px, 12px, and 14px radii in the current preview are local fitting values, not additions to the global radius scale.

**The Few Silhouettes Rule.** Cards, controls, sheets, and pills each keep one recognizable radius role; do not turn every label or container into a capsule.

## Components

### Buttons

Buttons are direct and tactile, with state carried by displacement, elevation, and contrast rather than extra color.

- **Shape:** Gently curved control (`8px` radius) with a `48px` global target floor.
- **Primary:** Coral Spark background, Abyss Navy label, bold uppercase Montserrat, and no competing Coral action. The browser preview uses a roomier `56px` height for its full-width session actions.
- **Secondary:** Tide Teal Dark with Foam text; outlined and ghost alternatives retain Foam text and use teal borders or restrained tonal press states.
- **Hover / Focus:** Web controls use a 3px Focus Aqua outline with 3px offset. Native controls use the shared Coral focus ring. Press feedback must remain visible under reduced motion.

### Cards / Containers

Cards are calm depth layers, not dashboard widgets.

- **Corner Style:** Continuous 16px radius.
- **Background:** Translucent Abyss Light over Abyss Navy, with a teal-tinted hairline.
- **Shadow Strategy:** Soft and structural; follow Elevation & Depth.
- **Internal Padding:** 24px at standard density, with 16px and 8px steps for compact rows and groups.

### Inputs / Fields

The shipped settings controls use grouped rows, a two-option language control, toggles, and a stepper rather than free-text fields.

- **Style:** Dark tonal group with 16px outer radius; individual controls keep a minimum 48px target.
- **Focus:** Visible focus outline or native focus treatment; never color alone.
- **Selected / Disabled:** Selected language and toggle states use Tide Teal Dark with Foam. Disabled controls use their own Abyss Light/Foam-muted pairing rather than reducing opacity on an enabled Coral control.

### Navigation

Global app navigation has exactly four roots: Home, Plan, History, and Settings. The bottom bar uses strong dark material, a top hairline, uppercase Montserrat labels, and at least two non-color active cues: brighter text/icon treatment and a short Tide Teal underline.

The desktop preview rail repeats those roots only as shortcuts into the phone artifact. It is visually quieter than the app, uses 48px rows, and disappears below `760px`; it must not acquire product metrics, account controls, or permanent mobile presence.

### Rationale Sheets

"Why" controls use a 48px target around a compact question-mark mark. They open a bottom sheet with a 24px top radius, visible dismissal, explanatory body copy, and a distinct source block. Rationale and provenance stay near the prescription they explain.

### Wet Mode

Wet Mode is the signature high-glare execution surface. Abyss Deep becomes the canvas, the countdown dominates in Roboto Mono, controls occupy large zones, and Coral marks the current productive action. Progress is segmented and state also changes through position, label, and fill, not hue alone.

## Do's and Don'ts

### Do:

- **Do** keep Abyss Navy, Foam, Tide Teal, and Coral Spark in their established semantic roles.
- **Do** preserve the four font jobs and tabular numerals for changing measurements.
- **Do** keep every interactive target at least 48px in the browser preview and preserve visible keyboard focus.
- **Do** label illustrative training plans, messages, and session results as preview-only sample data wherever browser composition changes disclosure visibility.
- **Do** honor reduced motion and preserve a legible state change when animation is removed.
- **Do** keep browser-only preview framing outside the product information architecture.

### Don't:

- **Don't** reinterpret Atlan as a metrics dashboard, competitive scoreboard, or desktop admin shell.
- **Don't** show streaks, red missed states, peer ranking, goal-completion bars, hype, or shame vocabulary.
- **Don't** place more than one Coral productive action on a screen or use Coral as ambient decoration.
- **Don't** use base Tide Teal for small text on Abyss backgrounds; use Readable Tide or Foam after checking contrast.
- **Don't** imply that preview state is a live account, persistent training record, completed adaptation engine, HealthKit or CloudKit sync, or production notification delivery.
- **Don't** copy the preview rail, device bezel, or desktop stage into the native app.
