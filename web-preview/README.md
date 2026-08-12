# Atlan browser preview

A faithful interactive React/Vite adaptation of the Atlan SwiftUI app. The preview uses the same information architecture, brand tokens, fonts, representative training content, bilingual chrome, rationale sheets, and Wet Mode interaction model.

The training plan and messages are illustrative preview data. Browser interactions are not persisted and do not imply production accounts, CloudKit, HealthKit, or notification delivery.

## Local development

```bash
pnpm install
pnpm dev
```

Open the URL printed by Vite. On desktop, Atlan appears inside a phone-scale preview station. At widths of 760px and below, it becomes a full-screen mobile web app.

## Production build

```bash
pnpm build
pnpm preview
```

The static site is generated in `dist/`. Vite uses relative asset paths, so the same build can be hosted from a domain root or repository subpath.

## Public sharing

The project includes Sites hosting metadata and a Cloudflare-compatible static worker entry generated during `pnpm build`. The repository also retains the GitHub Pages workflow as an alternate deployment path.
