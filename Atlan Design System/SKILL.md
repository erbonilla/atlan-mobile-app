---
name: atlan-design
description: Use this skill to generate well-branded interfaces and assets for Atlan Performance — a science-engineered endurance-coaching brand (swim, open water, triathlon, running) — either for production code or throwaway prototypes/mocks/decks. Contains essential design guidelines, colors, type, fonts, assets, and UI kit components for prototyping in the "Liquid Precision" visual language.
user-invocable: true
---

# Atlan Design Skill

Read `README.md` in this folder first — it has the full brand context, content fundamentals, visual foundations, and iconography rules. Then explore the rest of the folder.

## Key files

- `README.md` — brand context, voice, visual foundations, iconography
- `colors_and_type.css` — every design token (colors, type, spacing, radii, shadows, motion, glass) as CSS variables, plus base type roles. Link this in any HTML artifact.
- `assets/` — logos (primary color, black mark) and brand color reference. Copy these into your output; never inline-redraw them.
- `preview/` — small specimen cards demonstrating every token category. Read these for examples of correct usage.
- `ui_kits/web/` — high-fidelity React/JSX recreations of the Atlan web product. `Marketing.jsx` and `Dashboard.jsx` are the canonical reference for layout, voice, spacing, and component patterns.

## When creating visual artifacts

1. **Link `colors_and_type.css`** in your HTML — every color, font, spacing and motion value is already defined as a CSS variable. Use the variables, not raw hex/px.
2. **Copy logo assets out of `assets/`** — don't inline SVGs or generate new logo art.
3. **Dark mode is the default**. The "ocean is the home." Use `--bg-1` (Abyss Navy) as the canvas. Add `.light` to body for light surfaces (print, PDFs, training-plan bodies).
4. **Use Phosphor icons** — see iconography section in `README.md` for canonical name → concept mapping. Either link from `https://unpkg.com/@phosphor-icons/react@2` (production) or copy the inline-SVG recreations from `ui_kits/web/Icons.jsx` (self-contained).
5. **Voice matters**: data first, encouragement second, sign-off third. Lead with a metric. End with "Let's push." or "Relentless forward motion." See README CONTENT FUNDAMENTALS.
6. **No emoji. No unicode arrows or stars.** Phosphor icons only.
7. **Motion**: Liquid (0.6s) for organic / brand moments; Precision (0.2s) for data / clicks. Never mix in one element.
8. **CTAs**: Coral Spark = primary action. Tide Teal = secondary. The two are never the same weight.

## When working on production code

Read `colors_and_type.css` for tokens; lift them as-is into your CSS / Tailwind config / theme file. Read `ui_kits/web/styles.css` for component-level CSS patterns. Read `ui_kits/web/*.jsx` for React component structure (these are reference recreations — feel free to lift logic and class names; the production codebase will have its own implementation underneath).

## When the user invokes this skill without further guidance

Ask them what they want to build or design (deck, landing page, dashboard mock, etc.), ask a few problem-specific questions (audience, tone, length, surfaces, variation count), and then act as an expert Atlan designer who outputs HTML artifacts or production code — depending on the need.

## Don'ts

- ❌ Don't use Tide Teal for body text under 18px on dark backgrounds (fails WCAG AA — 3.8:1).
- ❌ Don't use bouncy/spring easings. Atlan motion is smooth.
- ❌ Don't use bluish-purple gradients, rainbow gradients, or "AI-slop" gradient backgrounds. Stick to the four colors + the Currents pattern + photography.
- ❌ Don't use emoji in product UI.
- ❌ Don't draw your own SVG icons. Use Phosphor.
- ❌ Don't shame the athlete in copy.
- ❌ Don't crop, recolor, distort, or apply effects to the logo.

## Atlan in one paragraph

Atlan is a science-engineered endurance coaching brand: data-driven plans for adult athletes (swim, open water, run, triathlon) who have careers and families and finish lines. The aesthetic is "Liquid Precision" — calm, ocean-blue, sunrise-warm, surgically precise on data. Voice is Sage (70%) + Hero (30%): measure first, then push. Sign-off is **"Relentless forward motion."**
