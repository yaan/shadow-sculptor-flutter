---
name: release-workflow
description: >-
  Execute the project's release and ship workflows. Use when the user says
  "release it" (bump minor version, commit, tag, push) or "ship it" (also
  build a signed Android release App Bundle).
---

# Release & Ship Workflows

Run these project-specific release procedures when the user says **"release it"** or **"ship it"**.

## Version & Tag Convention
- `pubspec.yaml` uses `version: MAJOR.MINOR.PATCH+BUILD` (e.g., `1.2.2+5`).
- Git tags use `vMAJOR.MINOR.PATCH` (e.g., `v1.2.0`, `v1.2.2`).
- **Next minor version:** Increment `MINOR` by 1, reset `PATCH` to `0`, and increment `BUILD` by 1 (e.g., `1.2.2+5` -> `1.3.0+6`, tag `v1.3.0`).

---

## Workflow 1: `"release it"`

1. **Check workspace state:** Run `git status` and `git tag --sort=-v:refname` to confirm pending changes and the latest tag/version.
2. **Bump minor version:** Update `version:` in `pubspec.yaml` to the next minor version and increment `+BUILD`.
3. **Commit & tag:** Stage all intended changes (including `pubspec.yaml`), commit with a clear message, and create a tag `v<MAJOR>.<MINOR>.0`.
4. **Push to GitHub:** Push both the branch and the new tag:
   ```powershell
   git push origin master v<MAJOR>.<MINOR>.0
   ```
5. **Verify:** Confirm `git status` is clean and the push output shows both the branch update and `[new tag]`.

---

## Workflow 2: `"ship it"`

1. **Check workspace state & tests:** Run `git status`, `git tag --sort=-v:refname`, and `flutter test` to ensure tests pass before building.
2. **Bump minor version:** Update `version:` in `pubspec.yaml` to the next minor version and increment `+BUILD`.
3. **Build signed Android App Bundle:** Run:
   ```powershell
   flutter build appbundle --release
   ```
   Verify `build/app/outputs/bundle/release/app-release.aab` is produced. (Requires `android/key.properties` and the upload keystore.)
4. **Commit & tag:** Stage all intended changes (including `pubspec.yaml`), commit, and tag `v<MAJOR>.<MINOR>.0`.
5. **Push to GitHub:**
   ```powershell
   git push origin master v<MAJOR>.<MINOR>.0
   ```
6. **Verify:** Confirm `app-release.aab` exists, `git status` is clean, and the commit + tag are pushed.
