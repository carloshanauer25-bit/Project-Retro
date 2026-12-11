# Project Retro — Status

Snapshot: 2026-12-11. Repo: `/opt/data/workspace/Project-Retro` (branch `main`, remote `https://github.com/carloshanauer25-bit/Project-Retro.git`, public, pushed at `d16d91c`; emulator/license commit `a26a25f` is also pushed). Copies of this file and `NEXT_STEPS.md` also live in `/opt/data/workspace/project_retro/`.

## Where things stand

Project Retro now has a **Prototype 0.1 SwiftUI vertical slice**, not just a scaffold. The repo contains 99 Swift files: the original 14 models and 7 service protocols, plus app entry, dependency container, root navigation, Home/Library/Settings/Discover/Music views, theme tokens/catalog/JSON, layout presets, JSON persistence, file import with SHA-256, sample data, and unit tests.

The app has not been compiled, signed, or run on iOS. This container has no Swift/Xcode toolchain. Validation is structural plus documentation; the Mac/Xcode build and iPhone 15/LiveContainer test are still required.

`design.md` is locked for 0.1: genre Loud, Midnight/Paper tokens, one 18pt radius, SF Pro/SF Symbols, spring motion, and defined Empty/Error/Win states. `project.yml` generates the iOS app and unit-test targets via XcodeGen.

## What exists

| Area | Contents | State |
|---|---|---|
| `ProjectRetro/App/` | `ProjectRetroApp` (`@main`), `AppContainer`, `RootView` with six tabs | Implemented; needs Xcode target/build |
| `ProjectRetro/Core/Models/` | Models plus `AppSettings`, `LibraryData`, `SystemCatalog`, `Game.caseArtworkURL`/`preferredEmulatorCoreID`, edit metadata | Codable/Hashable; `Game` extended for case art and manual metadata |
| `ProjectRetro/Core/Storage/` | `JSONFileStore`, `ManagedFileStorage`, `JSONFileDatabase`, `Checksum` (streaming SHA-256), `JSONSaveStateStore` | Implemented; save-state metadata lives in `SaveStates/` |
| `ProjectRetro/Core/Stores/` | `LibraryStore` protocol + `JSONLibraryStore` (imports, duplicates, managed copies, artwork, playtime, remove, artwork cleanup), `SettingsStore` protocol + `JSONSettingsStore` (ObservableObject), `JSONMusicStore` | Implemented; persistence integration on device still needs a test |
| `ProjectRetro/Core/Downloads/` | `DownloadManager` with progress, cancellation, retry, checksum verification | Implemented |
| `ProjectRetro/Core/Support/` | `SampleLibrary` (five clearly labelled demo games, no ROM files) | Implemented; seeded once |
| `ProjectRetro/Themes/` | `Theme` now carries inline `ThemeTokens?`; `ThemeColor`, `ThemeTokens`, `ThemeManifest`, `ThemeCatalog`, `Theme+SwiftUI`, `LayoutCatalog` | Implemented; themes load from bundled JSON with fallback |
| `ProjectRetro/Features/Home/` | `HomeView`, `GameTileView`, `GameArtworkView`, `WidgetCard`, `WidgetKind`, `WidgetView` | Implemented: 3DS and Grid presets, category pills, featured card, widget strip |
| `ProjectRetro/Features/Widgets/` | `WidgetEditorView` | Implemented: add/move/remove widget placements, persisted in settings |
| `ProjectRetro/Features/Library/` | `LibraryView`, `GameCardView`, `GameDetailView`, `GameEditView`, `NewGameView`, `CollectionsView` | Implemented: search/favorites, cards, details, artwork/case-art picker, manual system/metadata edit, collections, playtime, remove, duplicate import |
| `ProjectRetro/Features/Settings/` | `SettingsView`, `EmulatorLicenseSection`, `SystemCoverageSection`, `PlayRequirementsSection` | Implemented: layout/theme pickers, version, emulator candidate/license list, system coverage matrix, per-system play-requirements checklist, library reset that restores the five sample entries |
| `ProjectRetro/Features/Discover/` | `DiscoverView`, `AddSourceView`, `JSONCatalogSource`, `JSONSourceManager` | Implemented: search/filter, JSON catalog fetch, checksum-verified download, add-source form |
| `ProjectRetro/Features/Music/` | `MusicView`, `MusicPlayer`, `MusicStore`, `NewPlaylistView` | Implemented: local AVFoundation playback, playlists, import, track/playlist management |
| `ProjectRetro/Emulation/` | Core interfaces, candidate registry with published licenses, system coverage matrix, play-requirements catalog, save-state store/UI | Interfaces and save-state plumbing implemented; candidate licenses/coverage/checklists are listed, but no runtime/cores, so play is not possible |
| `ProjectRetro/Sources/` | `SourceAPI` interfaces, `JSONCatalogSource`, `JSONSourceManager` | JSON catalog/search flow implemented; site-specific adapters later |
| `ProjectRetro/Resources/DefaultThemes/` | `midnight.json`, `paper.json` | Implemented and bundled via `project.yml` |
| `ProjectRetro/Tests/UnitTests/` | Duplicate import, layout presets, settings JSON round-trip, save states, emulator catalog/license checks, system coverage, play requirements | Swift Testing tests; need a Mac test run |
| `design.md` | Locked design with Pass 1/Pass 2 and state designs | Complete for 0.1 |
| `project.yml` | XcodeGen app + unit-test spec, iOS 26, iPhone 15 family | Added; generated on Mac |
| `Scripts/verify_scaffold.py` | Updated verifier: design lock, UI entry points, theme JSON, brace balance, artifacts | Passing |

`README.md` and `.gitignore` match the tree. There is no `Package.swift` (app target, not a library) and no committed `.xcodeproj`/`.ipa`/certs.

## What is intentionally deferred

- **Emulation**: runtime implementation, cores/emulator apps, video/audio/input bridges, save-state execution, launch adapters, JIT/non-JIT behavior, performance measurement. Save-state storage and UI exist behind the interfaces, but no runtime can execute them. Candidate licenses (including Manic Emu and MeloNX), a 19-system coverage matrix, and per-system play-requirements checklists are recorded on About and in `docs/CORES.md`, `docs/PLAY_REQUIREMENTS.md`, and `docs/LICENSING.md`. Manic is the embedded target; a companion handoff adapter can launch an installed Manic with a user file, but no emulator is embedded or bundled and no binary/core is vendored. See `docs/EMBEDDED_MANIC.md`.
- **Sources/downloads**: site-specific adapters and parsers, extraction, and a full in-app store. The JSON catalog adapter, unified search, download manager with checksum verification, and cancellation/retry exist; remote fetch/failure paths are not exhaustively tested.
- **Music**: background audio, gapless/seek edge cases, and external service integrations. Local playback, playlists, import, Now Playing Info, and auto-next exist.
- **Advanced home customization**: user-defined layouts, folders, drag-and-drop, icon packs, multiple pages, and per-layout grid sizes. The add/remove/reorder widget editor and two presets exist.
- **Library extras**: ZIP/folder imports, multi-disc grouping, external metadata matching, and storage-management UI. Manual system/metadata editing, collections, artwork/case-art, duplicate detection, and playtime are built.
- **Packaging/release**: generated `.xcodeproj`, IPA, signing assets, LICENSE file, GitHub remote/push.

## Verification performed

- `python3 Scripts/verify_scaffold.py` → exits 0: “OK: prototype structure verified; design locked; no build artifacts present.” (79 required files, 99 Swift files, 14 models, 7 protocols. Emulator catalog/license, companion handoff, embedded Manic target, system coverage, and play-requirements tests included.)
- Brace/parenthesis balance checked across all Swift files by the verifier.
- `git status` clean; prototype commits `04d7610`, `4edb643`, and `150e793`, plus the emulator/license commit `a26a25f`, the system-coverage commit `ad08d80`, the play-requirements commit `3447532`, the Manic Emu/MeloNX integration commit `2066d60`, the status record `2eddd80`, and the embedded Manic target commit `d16d91c`, are pushed to `origin/main`.
- No Swift compiler/toolchain exists here, so nothing was compiled, signed, or run on iOS. All validation is structural and documentation-based.

## Consistency fixes

1. `README.md` no longer claims “scaffold only / no UI”; it describes the 0.1 slice and the Mac-only build gap.
2. `PROJECT_STATUS.md` counts and states are updated from 36 Swift/14 models/7 protocols to 99 Swift files and the new files.
3. `NEXT_STEPS.md` now starts with the Mac build/run and fix-compile loop instead of “nothing UI-related can start.”
4. `docs/tasks.md` Prototype 0.1 items are marked complete where the code exists; device/acceptance and remaining library/extraction work stay open.
5. Decision 6 (visual style) is resolved by `design.md` (Loud, Midnight/Paper); decision 8 (frontend design skill) is resolved by adding Part 5 to `SKILL.md` and absorbing Parts 0–5 for frontend work.
6. The old verifier’s “no SwiftUI” rule was replaced with UI-entry-point, design-lock, and theme checks; the old forbidden `@main`/`import SwiftUI` markers were removed.
7. Session cleanup fixes: `GameDetailView` no longer shadows the attach-file importer or has an orphaned handler; `LibraryView` falls back to all games when a collection disappears; `WidgetView` uses the newest game for “Recently played”; `MusicView` refreshes after import/playlist changes and plays playlist tracks in order; `DownloadManager` cancels/retries safely and cleans temporary downloads; `JSONSaveStateStore` writes metadata beside blobs; `LibraryStore` removes managed artwork on delete/reset; `SettingsView` reset re-seeds demo data.
8. `PROJECT_STATUS.md`, `NEXT_STEPS.md`, `docs/tasks.md`, `design.md`, and `README.md` were reconciled with the implemented slice: six tabs, local music player, JSON Discover/download flow, 13 widget kinds with editor, manual metadata editing, and save-state plumbing. The remaining gaps are runtime/cores, site-specific adapters, ZIP/folder imports, external metadata matching, and Mac verification.

## Open decisions

| # | Decision | Status |
|---|---|---|
| 1 | Play button behavior | Resolved: automatic with fallback (design/plan; runtime later) |
| 2 | ROM storage | Resolved: both, centralized copy default, originals preserved |
| 3 | Emulator priorities | **Open** — Delta/PPSSPP/RetroArch/DolfiniOS/Provenance/other; candidate licenses are listed, but no core work until approved |
| 4 | Essential features | Resolved: per-game selection, auto-detection, playtime, save states; defer RetroAchievements/cloud sync |
| 5 | JIT-dependent apps the user runs | **Open** — needed for iOS 26/JIT compatibility checks |
| 6 | Visual style | Resolved: Loud; Midnight default, Paper alternate |
| 7 | Ambition | Resolved: combination, useful first |
| 8 | Frontend design skill | Resolved: Parts 0–4 plus newly added Part 5 (Swift Testing/XCUITest); frontend only |
| 9 | Core/emulator binaries and licenses | **Blocked** — candidate licenses recorded; human approval/license review required before binaries/integration |
| 10 | GitHub repository | **Done** — pushed through `3447532` to public `carloshanauer25-bit/Project-Retro` (`origin/main`). |

Blocked on external inputs: Mac/Xcode build machine, core/emulator binaries and license review. Candidate licenses are recorded on About and in the docs; GitHub is pushed; no GitHub action remains.

## Recommended order of work

1. **Mac build/run first.** Generate the Xcode project with XcodeGen (or create it manually), build for iPhone 15, fix compile errors, install via LiveContainer/SideStore, and run the 0.1 acceptance test: import a legally owned file → library/details → switch layout → force-quit/relaunch → data intact. No emulator is required for this.
2. **Fix compile/runtime issues.** The verifier cannot catch Swift type errors or SwiftUI API mismatches; expect a Mac-only fix pass.
3. **Phase 1 — foundation/settings/persistence.** Add integration persistence test (terminate/relaunch), migrations if the JSON store outgrows its scope, logging/error handling polish, collections/favorites UI if desired.
4. **Phase 2 — library/file manager.** ZIP/folder imports, multi-disc grouping, manual metadata, collections, sorting/filtering, storage management.
5. **Phase 3 — home/themes.** Layout engine/presets, folders/pages/dock, widget framework/editing, theme JSON assets, saved user layouts.
6. **Phase 4 — discover/sources.** Real adapters, validation, unified search, and download manager with checksum verification/cancellation/retry; extraction and storage management remain.
7. **Phase 5 — emulation, one core only.** After decisions 3/5 and license review; real-device JIT/non-JIT test inside LiveContainer + SideStore.
8. **Phases 6–8** — additional systems/features, music/advanced widgets, polish/1.0 release prep.

Definition of done for 1.0 remains the 12-item checklist in `docs/MILESTONES.md`; it is still 0/12 verified on device because none of the functional items has been built/run end-to-end. Prototype 0.1 items exist in code but are not Mac-verified.