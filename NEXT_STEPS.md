# Project Retro — Next steps

**Where things stand:** Prototype 0.1 SwiftUI slice is implemented in `/opt/data/workspace/Project-Retro` (commit `150e793` plus emulator/license/system-coverage/play-requirements updates, pushed to public `carloshanauer25-bit/Project-Retro` on `origin/main`). 97 Swift files include six-tab navigation, Home/Library/Settings/Discover/Music, local AVFoundation music playback, JSON catalog discovery with checksum-verified downloads, widget editor, manual metadata/collections editing, JSON persistence, managed imports with SHA-256 duplicate detection, theme JSON, layout presets, demo data, and unit-test suites. The About page lists seven emulator candidates with published licenses, including Manic Emu and MeloNX, a 19-system coverage matrix, and a per-system play-requirements checklist. `design.md` is locked and `python3 Scripts/verify_scaffold.py` passes structurally.

The app has **not** been compiled, signed, or run on iOS: this container has no Swift/Xcode toolchain. The next step is the Mac, then real-device acceptance testing.

## Do next, in this order

1. **Mac: generate and build.** Install XcodeGen if needed (`brew install xcodegen`), run `xcodegen generate`, then build for iPhone 15 with Xcode 26 SDK. If XcodeGen is unavailable, create an Xcode project manually and add the `ProjectRetro` folders plus `project.yml` settings (iOS 26, app target, unit-test target, bundled theme JSON).
2. **Fix compile errors.** Expect Mac-only fixes: SwiftUI availability, `ContentUnavailableView`, file-importer type choices, JSON resource bundling, and the app/test target linkage. The verifier checks structure, not Swift types.
3. **Run the 0.1 acceptance test on device.** Open → 3DS home → import a legally owned game file → library/details with artwork/placeholder → add case art → switch 3DS/Grid → force-quit/relaunch → confirm library, settings, and layout persist. No emulator is required. Check empty state, duplicate import rejection, and reset.
4. **Fix device-only issues.** File picker scopes, managed copies surviving relaunch, theme JSON bundle lookup, Dynamic Type, and LiveContainer/SideStore launch behavior.
5. **Phase 1 — foundation/persistence polish.** Add an integration persistence test (terminate/relaunch), decide whether JSON is enough or SQLite/SwiftData is needed, add logging/error handling polish, and finish collections/favorites UI if in scope (manual metadata editing and collections UI already exist).
6. **Phase 2 — library/file manager.** ZIP/folder imports, multi-disc grouping, external metadata matching, and storage management; manual metadata editing, collections, artwork/case-art, duplicate detection, and playtime already exist.
7. **Phase 3 — home/themes.** User-defined layouts, folders/pages/dock, saved user layouts, theme assets, and advanced widget behavior; two presets, a 13-kind widget framework, and an add/remove/reorder editor already exist.
8. **Phase 4 — discover/sources.** Site-specific adapters and parsers, extraction, and a full in-app store; the JSON catalog adapter, unified search, download manager with checksum verification/cancellation/retry, and add-source form already exist, while extraction remains.
9. **Phase 5 — emulation, Manic embedded first.** After decisions 3/5 and license review; real-device JIT/non-JIT test inside LiveContainer + SideStore. The embedded Manic target needs source/framework export and AGPL/combined-work review; a companion handoff adapter is not embedding. Start with one representative Manic-supported system and a legally owned file.
10. **Phases 6–8** — additional systems/features, advanced widgets and music polish, cleanup/release prep; local playback, playlists, and import are built.

## Decisions still needed from the user

- Emulator priorities (3): Manic Emu first for companion handoff/integration; MeloNX for Switch after; Delta remains a smaller fallback. Licenses are recorded on About and in `docs/CORES.md`/`docs/LICENSING.md`; the handoff adapter is implemented but unverified on device.
- JIT-dependent apps the user runs (5): UTM, Dolphin, PlayStation/Nintendo emulators, other.
- Core/emulator binaries and licenses (9): candidate licenses are listed; which cores to bundle; human approval/license review required.
- GitHub repository (10): done — pushed commit `150e793` to public `carloshanauer25-bit/Project-Retro` on `origin/main`. `gh` 2.107 is logged in as `carloshanauer25-bit`.

Resolved: play behavior (automatic with fallback), ROM storage (both, centralized copy default), essential features (per-game selection, auto-detection, playtime, save states; defer RetroAchievements/cloud sync), visual style (Loud; Midnight/Paper), ambition (combination, useful first), and the frontend design skill (Parts 0–5; Part 5 added). Manual system/metadata editing, collections, local music playback, and the JSON catalog/download flow are built in 0.1.

## Do not do yet

- Do not add emulator binaries, cores, ROMs, or copyrighted content.
- Do not create an Xcode project, `.ipa`, signing assets, or push to GitHub without the human’s go-ahead.
- Do not claim a build or device test passed; this environment cannot compile or run iOS.

## Useful commands

```bash
cd /opt/data/workspace/Project-Retro
python3 Scripts/verify_scaffold.py   # structural check; passes; does not compile iOS
git status --short
```

On the Mac:

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project ProjectRetro.xcodeproj -scheme ProjectRetro -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Simulator builds are useful for UI checks; final JIT/LiveContainer testing must be on the iPhone 15. The verifier checks required files, the design lock, SwiftUI entry points, theme JSON, brace/parenthesis balance, and the absence of build artifacts; it does not compile or run the app.