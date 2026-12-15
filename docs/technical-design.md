# Silhouette Sculptor — Technical Design Document

**Package:** `shadow_sculptor` (`com.silhouettesculptor.app`)  
**Version:** `1.2.2+5`  
**SDK:** Dart `^3.14.0` / Flutter  
**Target Platforms:** Android & iOS (portrait-locked, offline-first)

---

## 1. Overview & Design Goals

**Silhouette Sculptor** is a 2D spatial puzzle game set in a miniature wooden workshop at night. Players place, slide, switch tracks, and rotate wooden, cutout, and stained-glass blocks in front of a warm lantern so their projected shadows and tinted light beams match a chalk target on the projection wall.

Key technical goals:
- **100% Offline-First:** All levels, audio assets, and player progression live on-device with no backend dependency.
- **Deterministic, Real-Time Scoring:** Synchronous 128×128 scanline rasterization evaluates shadow overlap and color mixing on every drag/rotation frame without async lag.
- **Zero-Bloat Architecture:** Uses Flutter's built-in `ChangeNotifier` + `ListenableBuilder` and `CustomPainter` rather than external state-management or game-engine frameworks.

---

## 2. Architecture Overview

The codebase follows a clean, layered **Model–Controller–View** structure with thin platform service wrappers:

```mermaid
flowchart TD
    Main["main.dart (App Composition)"] --> Progress["ProgressStore (ChangeNotifier + SharedPreferences)"]
    Main --> Sound["SoundService (audioplayers)"]
    Main --> Controller["GameController (ChangeNotifier)"]
    Main --> Scrapbook["ScrapbookScreen (Level Select)"]
    Main --> GameUI["GameScreen (Workshop UI)"]

    Scrapbook --> Progress
    Scrapbook --> Sound
    Scrapbook --> Levels["Levels & StoryChapters"]
    Scrapbook --> Update["UpdateService (in_app_update)"]

    GameUI --> Controller
    GameUI --> Dial["TurntableDial (Rotary Gesture + Haptics)"]

    Controller --> Levels
    Controller --> Projector["ShadowProjector (2D Projection Math)"]
    Controller --> Scorer["ShadowScorer (128x128 Bitmask Rasterizer)"]
    Controller --> Progress
    Controller --> Sound
```

### Layer Responsibilities

| Layer | Directory / File | Responsibility |
| --- | --- | --- |
| **Composition** | `lib/main.dart` | Locks portrait orientation, initializes `ProgressStore` and `SoundService`, wires `GameController`, and switches between `ScrapbookScreen` and `GameScreen`. |
| **Domain Models** | `lib/model/models.dart` | Immutable data types: `Vec`, `BlockType`, `GlassColor`, `Block`, `PlacedBlock`, `Track`, `LevelDefinition`, `StoryChapter`, `ShadowShape`. |
| **Level Catalog** | `lib/model/levels.dart` | Defines all 13 levels (`Levels.all`) grouped into 3 `StoryChapter`s (`Levels.chapters`) and geometry helpers. |
| **Projection** | `lib/model/shadow_projector.dart` | Projects `PlacedBlock`s along radial `Track`s onto normalized `0..1` wall space. |
| **Scoring** | `lib/scoring/shadow_scorer.dart` | Synchronous 128×128 scanline polygon rasterizer and 4-bit bitmask pixel-overlap scorer (`ScoreResult`). |
| **Game State** | `lib/game/game_controller.dart` | Manages placed blocks, selection, active track, 15° snap toggle, live recomputation, and the 1.5 s win-hold timer. |
| **Persistence** | `lib/game/progress_store.dart` | Persists completed level IDs, best scores, and mute preference via `shared_preferences`. |
| **Audio** | `lib/audio/sound_service.dart` | Plays bundled `.wav` effects (`wood_clack`, `dial_tick`, `lantern_chime`) via 3 `AudioPlayer` instances; safely no-ops in headless/test environments. |
| **Platform Updates** | `lib/services/update_service.dart` | Checks Google Play for flexible/immediate updates once per launch on Android via `in_app_update`. |
| **Presentation** | `lib/ui/` | Workshop theme (`Workshop` palette), `ScrapbookScreen`, `GameScreen` (projection wall, tabletop, block tray, dial bar, completion overlay), and `TurntableDial`. |

---

## 3. Core Subsystems & Algorithms

### 3.1 Shadow Projection (`ShadowProjector`)
Each placed block sits on a radial brass `Track` (`angleDegrees`) at a `depth` clamped to `[0.2, 1.0]` (`0.2` near the lantern, `1.0` near the wall) with `rotationDegrees` in `[0, 360)`:
- **Scale:** `shadowScale = (1.0 / clampDepth(depth)).clamp(1.0, 5.0)`.
- **Horizontal Center:** `wallCenterX = 0.5 + sin(trackAngleDeg) * clampDepth(depth) * 0.9`.
- **Vertex Transform:** Each polygon vertex is rotated by `rotationDegrees`, offset vertically by `block.heightOffset`, and scaled by `shadowScale` into normalized `0..1` wall coordinates (`y` down).

### 3.2 Rasterization & Scoring (`ShadowScorer`)
`ShadowScorer` maintains two `Uint8List(128 * 128)` buffers (`_targetPixels` loaded once per level, `_livePixels` updated on every move/rotation). Each pixel holds a **4-bit bitmask**:
- **Bit 0 (`1`):** Solid shadow.
- **Bits 1–3 (`1 << 1`, `1 << 2`, `1 << 3`):** `GlassColor.amber`, `GlassColor.cyan`, and `GlassColor.crimson` stained-glass light channels.

`_render` draws shapes in three deterministic passes:
1. `BlockType.solid` — ORs `_solidBit` into the buffer.
2. `BlockType.cutoutMask` — ANDs `~_solidBit` to carve negative-space openings out of solid shadows.
3. `BlockType.stainedGlass` — ORs `glassColor.maskBit` so overlapping colored beams combine into distinct bit combinations.

`ShadowScorer.compare(target, live)` computes:
- `matched`: pixels where `target[i] != 0 && live[i] == target[i]`.
- `spill`: pixels where `live[i] != 0` and it does not match a non-zero target.
- `score = ((matched - spill * 0.75) / totalTargetPixels).clamp(0.0, 1.0)`.

### 3.3 Gameplay & Win-Hold Loop (`GameController`)
- **Placement & Selection:** Tapping a block in the tray places it on `_activeTrack` at `depth: 0.7`, selects an already-placed block, or removes it if tapped while already selected.
- **Manipulation:** Dragging on the tabletop adjusts `depth`; `◀ / ▶` buttons shift the selected block across tracks sorted left-to-right by `angleDegrees`; `TurntableDial` rotates the block with optional 15° magnetic snap (`_snapWindow = 4.0°`) and `HapticFeedback.selectionClick()`.
- **Win Condition:** When `score >= 0.95` and `spillRatio <= 0.10`, a 16 ms periodic timer advances `_holdProgress` over `1500 ms`. Completing the hold sets `_completed = true`, plays `lantern_chime.wav`, and saves the score via `ProgressStore.recordCompletion`.

### 3.4 Progression & Chapters (`Levels` + `ProgressStore`)
13 levels are organized into 3 `StoryChapter`s:
1. **Chapter I · Simple Silhouettes** (Levels 1–3): Depth tracks & the brass turntable.
2. **Chapter II · Negative Space** (Levels 4–8): Carving light with cutout masks.
3. **Chapter III · Stained Glass** (Levels 9–13): Blending amber, cyan & crimson beams.

Levels unlock sequentially (`ProgressStore.isUnlocked(levelIndex)` checks completion of the previous level).

---

## 4. Project Structure

```text
shadow-sculptor-flutter/
├── .github/
│   └── workflows/
│       └── pages.yml               # GitHub Pages deployment for public-docs
├── android/                        # Android platform project & release signing config
├── ios/                            # iOS platform project
├── assets/
│   ├── audio/
│   │   ├── dial_tick.wav           # Turntable detent tick SFX
│   │   ├── lantern_chime.wav       # Level completion chime SFX
│   │   └── wood_clack.wav          # Block placement / track shift SFX
│   ├── icon/
│   │   ├── app_icon.png
│   │   └── play_store_512.png      # 512x512 Play Store icon
│   └── store/
│       └── feature_graphic_1024x500.png
├── docs/
│   ├── next-steps.md               # Roadmap & release checklist
│   └── technical-design.md         # This technical design document
├── public-docs/
│   └── index.html                  # Public landing / privacy page
├── lib/
│   ├── main.dart                   # App entry point & top-level screen switching
│   ├── audio/
│   │   └── sound_service.dart      # AudioPlayer wrapper for workshop SFX
│   ├── game/
│   │   ├── game_controller.dart    # Level state, input actions, win-hold timer
│   │   └── progress_store.dart     # SharedPreferences persistence for progress & mute
│   ├── model/
│   │   ├── levels.dart             # 13 level definitions & 3 StoryChapters
│   │   ├── models.dart             # Core domain models & enums
│   │   └── shadow_projector.dart   # Track-to-wall 2D projection math
│   ├── scoring/
│   │   └── shadow_scorer.dart      # 128x128 scanline rasterizer & bitmask scorer
│   ├── services/
│   │   └── update_service.dart     # Android Play Store in-app update check
│   └── ui/
│       ├── game_screen.dart        # Projection wall, dust motes, tabletop, tray, dial bar
│       ├── scrapbook_screen.dart   # Chapter list, level tiles, mini target thumbnails
│       ├── theme.dart              # Workshop color palette & ThemeData
│       └── turntable_dial.dart     # Custom-painted rotary dial with snap & haptics
├── test/
│   ├── levels_test.dart            # Validates solution bounds, block refs, chapter coverage
│   └── shadow_scorer_test.dart     # Unit tests for rasterizer, bitmasks, spill & all solutions
├── analysis_options.yaml           # Lint rules (flutter_lints)
├── pubspec.yaml                    # Dependencies & asset declarations
└── README.md                       # Quick-start, gameplay & Play Store release guide
```

---

## 5. Dependencies

Declared in `pubspec.yaml`:
- `flutter` / `material_ui` / `cupertino_icons`: UI framework and icons.
- `shared_preferences` (`^2.5.6`): Offline persistence for completed levels, best scores, and mute state.
- `audioplayers` (`^6.8.1`): Local `.wav` playback for tactile workshop sound effects.
- `in_app_update` (`^5.0.0`): Google Play flexible/immediate update flow on Android.
- `flutter_test` / `flutter_lints`: Unit testing and static analysis.

---

## 6. Verification & Testing

- **Unit Tests (`flutter test`):**
  - `test/levels_test.dart`: Verifies every level's `solution` projects within `[0.0, 1.0]` wall bounds, references valid block IDs and track indices, contains at least one non-cutout block, and that `Levels.chapters` covers `Levels.all` in order.
  - `test/shadow_scorer_test.dart`: Verifies perfect-match scoring (`1.0`), `0.75` spill penalty, empty-target handling, stained-glass color channel mismatch, and that every level's `solution` scores `1.0` against its own projected target.
