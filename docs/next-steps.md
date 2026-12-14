# Silhouette Sculptor (Flutter) — Next Steps & Roadmap

This document tracks the remaining work after porting **Phase 1**, **Phase 2**, and the mobile UX refinements (track-shift arrows, tray-only selection, and high-contrast selection outline) to Flutter.

> **Maintenance rule:** Update this file whenever a step is completed, split, or changed.

---

## Phase 3: Storybook Progression & Polish

### 1. Level-Select Scrapbook & Local Progress Persistence
- [ ] Group levels into **Storybook Chapters** (e.g., *Chapter 1: Simple Silhouettes* for levels 1–3, *Chapter 2: Negative Space* for levels 4–8, *Chapter 3: Stained Glass* for levels 9+).
- [ ] Add a **Scrapbook / Level Select** screen showing unlocked levels, best match percentages, and chapter progress.
- [ ] Persist progress 100% offline using `shared_preferences` or `sqflite`.

### 2. `stainedGlass` Prism Blocks
- [ ] Add colored glass blocks (Amber, Cyan, Crimson) using `BlockType.stainedGlass`.
- [ ] Render tinted light beams on the projection wall (`BlendMode.multiply` / additive tinting) where beams overlap instead of dark shadows.
- [ ] Extend `ShadowScorer` to validate colored target zones alongside solid and cutout silhouettes.
- [ ] Add 4–5 new levels built around mixing colored light beams.

### 3. Atmosphere & Tactile Audio
- [ ] Add **floating dust motes** drifting gently inside the warm lantern light cone.
- [ ] Add **wooden clack** and **completion chime** sound effects via `audioplayers` / `soundpool` (bundled offline audio assets, with a mute toggle).

---

## Platform Packaging
- [ ] Verify Android APK sideload / release signing.
- [ ] Build & test on iOS via macOS / Xcode (or CI such as Codemagic / GitHub Actions).
