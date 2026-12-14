# Silhouette Sculptor (Flutter) — Next Steps & Roadmap

This document tracks progress across **Silhouette Sculptor** (`com.silhouettesculptor.app`).

> **Maintenance rule:** Update this file whenever a step is completed, split, or changed.

---

## Phase 3: Storybook Progression & Polish (Implemented)

### 1. Level-Select Scrapbook & Local Progress Persistence
- [x] Group levels into **Storybook Chapters** (*Chapter I: Simple Silhouettes* 1–3, *Chapter II: Negative Space* 4–8, *Chapter III: Stained Glass* 9–12).
- [x] Add a **Scrapbook / Level Select** screen showing unlocked levels, best match percentages, mini target thumbnails, and chapter progress.
- [x] Persist progress 100% offline using `shared_preferences`.

### 2. `stainedGlass` Prism Blocks
- [x] Add colored glass blocks (Amber, Cyan, Crimson) using `BlockType.stainedGlass`.
- [x] Render tinted light beams on the projection wall (`BlendMode.plus`) where beams overlap instead of dark shadows.
- [x] Extend `ShadowScorer` to validate colored target zones (4-bit channel mask) alongside solid and cutout silhouettes.
- [x] Add 4 new levels (9–12) built around mixing colored light beams.

### 3. Atmosphere & Tactile Audio
- [x] Add **floating dust motes** drifting gently inside the warm lantern light cone.
- [x] Add **wooden clack**, **dial tick**, and **completion chime** sound effects via `audioplayers` (bundled offline `.wav` assets in `assets/audio/`, with a mute toggle).

---

## Platform Packaging & Next
- [x] Android release signing via `android/key.properties` + Play Store assets (`assets/icon/play_store_512.png`, `assets/store/feature_graphic_1024x500.png`, `public-docs/index.html`).
- [x] Google Play Store internal testing track set up for the latest version (`v1.2.0+3`).
- [ ] Playtest Chapter III (levels 9–12), audio/dust-mote polish, and Play flexible in-app updates on a physical Android device via the internal test track.
- [ ] Promote from internal testing to closed/production release on Google Play Store.
- [ ] Build & test on iOS via macOS / Xcode (or CI such as Codemagic / GitHub Actions).
