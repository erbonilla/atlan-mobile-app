# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Stack

- Native product: SwiftUI, Swift 6, iOS 18+
- Browser preview: React, TypeScript, and Vite, confirmed by the owner on 2026-08-12
- Distribution: static production output prepared for public deployment; hosting provider remains undecided

## Users

- Primary product users: endurance athletes checking a training plan, understanding the reason behind a prescription, and completing a session. This is derived from the implemented iOS workflows and copy.
- Browser-preview audience: the product owner, collaborators, reviewers, and people receiving a shared public link. The owner confirmed that the web surface should remain a faithful interactive preview of the iOS app.

## Product Purpose

Atlan turns an endurance-training plan into a calm daily decision: see what is planned, understand why it is appropriate, and start the session without navigating a metrics dashboard. Success means the athlete can act quickly while the plan adapts without shame-based or competitive feedback.

## Positioning

Atlan is moment-first rather than dashboard-first. It reports training state as plain-language meaning, keeps rationale and sources close to prescriptions, and treats adjustment or skipping as legitimate outcomes instead of failure states.

## Operating Context

- The native app is designed for quick phone checks and a high-glare, wet-use session mode.
- The browser version is a public, interactive product preview used with mouse, keyboard, touch, and responsive browser sizes.
- English and Spanish interface chrome are authored together. Coach messages and session prescriptions may remain in their authored language.

## Capabilities and Constraints

- Four roots: Home, Plan, History, and Settings.
- First-run onboarding, session detail, sourced rationale sheets, session execution, plan/history views, bilingual settings, and preference controls.
- The browser version is a faithful demonstration, not a claim of production web persistence, notifications, HealthKit access, CloudKit sync, or a completed adaptation engine.
- Illustrative training data is retained as demonstration content and must not be presented as user research or live athlete data.
- Dark mode is the product surface. Light mode exists only for export in the native specification.
- Coral is reserved for productive primary actions and should appear at most once per screen.

## Brand Commitments

- Product name: Atlan.
- Locked palette: Abyss Navy `#0B2A3C`, Tide Teal `#0E8A9A`, Coral Spark `#FF6A3D`, and Foam `#ECF7F8`.
- Brand typography: Outfit for the wordmark, Montserrat for headings, Lato for body copy, and Roboto Mono for measurements.
- Voice balances quiet guidance with brief moments of action. No streaks, red missed states, peer ranking, goal-completion bars, hype, or shame vocabulary.
- The browser preview must preserve the existing iOS information architecture and recognizable component language rather than reinterpret the brand.

## Evidence on Hand

- Implemented iOS source: `AtlanApp/Atlan/`
- Shared domain and design packages: `AtlanApp/Packages/`
- Design specification: `ATLAN_iOS_DESIGN_SPEC.md`
- Conflict resolutions and verified token corrections: `ATLAN_CONFLICTS_TO_RESOLVE.md`
- Existing design-system CSS and assets: `Atlan Design System/` and `AtlanApp/Atlan/Assets.xcassets/`
- The repository contains illustrative/sample sessions and coach content. It does not contain evidence that the browser version has real accounts, persistence, production notification delivery, or athlete-specific live data.

## Product Principles

1. The athlete's present decision outranks the dashboard.
2. Explain prescriptions with accessible rationale and visible provenance.
3. Adapt silently without manufacturing failure states.
4. Preserve one clear productive action per moment.
5. Keep the preview honest about simulated data and unavailable platform services.

## Accessibility & Inclusion

- Maintain WCAG 2.2 AA contrast, 48px minimum interactive targets, visible keyboard focus, reduced-motion behavior, and layouts that do not depend on color alone.
- Preserve English and Spanish controls as paired product behavior.
- The browser preview must work from narrow mobile widths through desktop layouts and support touch, mouse, and keyboard input.
