# Silhouette Sculptor (Flutter)

Cross-platform (Android & iOS) Flutter port of **Silhouette Sculptor**, a cozy, offline-first 2D spatial puzzle game set in a miniature wooden workshop at night.

## Gameplay

- Tap a block in the **bottom tray** to place or select it (tap again while selected to remove it).
- Drag anywhere on the **tabletop** to slide the selected block along its brass track (`depth` 0.2 near lantern .. 1.0 near wall).
- Use the **◀ / ▶** arrows on multi-track levels to shift the selected block between brass tracks.
- Rotate the selected block with the **turntable dial** (0°–360°, optional 15° snap, haptic ticks).
- Match the chalk target at 95% or better with low spill, and hold it for 1.5 seconds to win.

## Architecture

| Area | File | Role |
| --- | --- | --- |
| Models | `lib/model/models.dart` | `Block`, `PlacedBlock`, `Track`, `LevelDefinition`, `BlockType` |
| Projection | `lib/model/shadow_projector.dart` | Rotate, scale by `1/depth`, offset by track angle |
| Scoring | `lib/scoring/shadow_scorer.dart` | Synchronous 128×128 scanline rasterizer & pixel-overlap scorer |
| Levels | `lib/model/levels.dart` | Levels 1–8 (silhouettes & negative-space cutouts) |
| State | `lib/game/game_controller.dart` | Placement, tray selection, track shifting, win-hold timer |
| UI | `lib/ui/game_screen.dart`, `lib/ui/turntable_dial.dart` | Projection wall, tabletop, tray, dial |

## Build & Test

```sh
flutter test
flutter build apk --debug
```

## Play Store Release (Android)

1. Generate an upload keystore (one-time, keep it backed up outside git):
   ```sh
   keytool -genkey -v -keystore android/app/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` (git-ignored):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. Build the signed App Bundle:
   ```sh
   flutter build appbundle --release
   ```
   Upload `build/app/outputs/bundle/release/app-release.aab` to Play Console.
   A 512×512 store icon is available at `assets/icon/play_store_512.png`.

For iOS builds, run `flutter build ios` on macOS with Xcode.
