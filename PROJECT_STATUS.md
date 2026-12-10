# Project Retro — Status

Snapshot: 2026-12-10. Repo: `/opt/data/workspace/Project-Retro` (branch `main`, no remote,
baseline `5c08f07` + the doc-only fixes described below). Copies of this file and
`NEXT_STEPS.md` also live in `/opt/data/workspace/project_retro/`.

## Where things stand

Project Retro is a **documentation-and-interface scaffold**, not a running app. The repo
contains 36 Swift files: 14 model declarations and 7 service protocols, plus README
placeholders and five docs. There is no SwiftUI/UI code, no Xcode project, no binaries,
no cores/emulator apps, no ROMs, and no persistence implementation. `Scripts/verify_scaffold.py`
passes; validation is structural only because there is no Swift toolchain here.

The scaffold was built deliberately UI-free because a `skill.md` that governs app building
and frontend design has not arrived yet (it is expected in the user's ChatGPT data-export
zip). Every UI-sensitive item is therefore deferred, not unfinished by accident.

## What exists

| Area | Contents | State |
|---|---|---|
| `ProjectRetro/App/` | `AppConfiguration` defaults (name, iOS 26, iPhone 15), `DependencyContainer` protocol (Database, FileStorage, NetworkClient, RetroLogger) | Interfaces only; concrete container needs the Xcode app target |
| `ProjectRetro/Core/Models/` | `Game`, `GameFile`, `ConsoleSystem`, `PlaySession`, `SaveState`, `GameCollection`, `Source`, `Download` (+ `DownloadStatus`), `Playlist`, `Track` | Pure Codable/Hashable models; no persistence |
| `ProjectRetro/Core/` | `AppError`, `RetroLogger`, `NetworkClient`, `FileStorage`, `Database` protocols | Boundaries only; no implementations |
| `ProjectRetro/Emulation/` | `EmulatorCore` registry model + `EmulatorCapabilities`, `EmulatorCoreRuntime` protocol (renamed from the brief's conceptual `EmulatorCore` to avoid the name collision), `EmulatorAdapter` + `LaunchMethod`/`EmulationTarget`/`LaunchResult`, `CoreManager`, `SaveStateStore`, READMEs | Interfaces and documentation only; no runtime, renderer, input/audio bridge, or core |
| `ProjectRetro/Sources/` | `SourceGame`, `SourceCapabilities` + `SourceTrustLevel`, `GameSource`, `DownloadableGameSource`, `SourceManager`, READMEs | Contracts only; no adapters, parsers, or download manager |
| `ProjectRetro/Themes/` | `Theme`, `HomeLayout` + `LayoutKind` (3DS, Wii, PSP/XMB, Vita, Grid, Custom) + `WidgetPlacement`/`IconPlacement` | Data shape only; no presets, themes, or layout engine |
| `ProjectRetro/Features/` | Seven identifier-only enums: Home, Library, Discover, Emulator, Music, Widgets, Settings | IDs only; no view models or UI |
| `ProjectRetro/Resources/` | `Assets.xcassets/Contents.json`, READMEs for default sources/themes | Placeholder catalog; no assets, themes, or source data |
| `ProjectRetro/Tests/` | Unit/integration README placeholders | No test target |
| `docs/` | `ARCHITECTURE.md`, `MILESTONES.md`, `tasks.md`, `CORES.md`, `LICENSING.md` | Accurate to the code (see fixes below) |
| `Scripts/verify_scaffold.py` | Required-file, declaration, forbidden-marker, and artifact checks | Passing (39 required files, 36 Swift, 14 models, 7 protocols) |

`README.md` and `.gitignore` match the tree. `.gitignore` covers Xcode/build outputs,
signing assets, and common ROM/save/state patterns. There is no `Package.swift` (intentionally
an app target, not a library package) and no Xcode project.

## What is intentionally deferred

- **All UI/frontend work**: screens, layouts, themes, icons, visual design. Blocked on the
  pending `skill.md`; the brief forbids designing the frontend without it.
- **Emulation**: runtime implementation, cores/emulator apps, video/audio/input bridges,
  save-state execution, launch adapters, JIT/non-JIT behaviour, performance measurement.
  No core binaries are vendored, and none may be added without license/redistribution review.
- **Sources/downloads**: adapters, parsers, unified search, download manager, extraction,
  checksum verification, duplicate detection. Only protocols exist.
- **Music**: playback, playlists UI, background audio. `Playlist`/`Track` models only.
- **Persistence/app plumbing**: SwiftData/SQLite implementation, concrete services, app target,
  migrations, crash-safe writes. Models exist; `Database` only exposes `isAvailable`/`flush`/`reset`.
- **Packaging/release**: Xcode project, IPA, signing assets, LICENSE file, GitHub remote/push.
- **Visual assets**: no placeholder images, themes, or source data are committed.

## Consistency issues found and fixed

Only documentation was changed. No Swift code, model, protocol, or repo structure was modified.

1. **README documentation index omitted `docs/LICENSING.md`** even though the repository-layout
   line listed licensing notes. Added the missing bullet.
2. **`docs/ARCHITECTURE.md` contradicted itself on launcher vs. integration.** It said the app
   "is not a launcher for separately installed emulator apps", while the same document and
   `docs/CORES.md` support `EmulatorAdapter` launch paths (URL scheme, document handoff, share
   extension, manual launch) for full emulator apps such as Delta/PPSSPP/RetroArch/DolfiniOS/
   Provenance. Reworded to: one app, not a *collection* of emulator apps; embedded cores preferred,
   companion emulator apps launched through an adapter when used.
3. **`docs/ARCHITECTURE.md` described `Features/` as "intentionally empty of UI"**, but the folder
   contains identifier-only `Feature.swift` enums. Clarified to "IDs only; no view models or UI".
4. **Handoff note inaccuracy (not a repo file):** it claimed `verify_scaffold.py` checks brace
   balance. The script checks required files, declarations, forbidden Swift markers, and forbidden
   artifacts; it does not count braces. Brace balance was checked separately (all 36 files balanced).
   Recorded so the next session does not assume the script covers it.

Checked and found accurate: file count (36 Swift), model count (14) and names, protocol count (7),
`Tests/` location (`ProjectRetro/Tests/`, not repo root), `Themes/` subfolders, `EmulatorCore`
model vs. `EmulatorCoreRuntime` protocol distinction, `DownloadStatus` cases, `LayoutKind` cases,
the brief's `EmulatorCore`/`GameSource` conceptual snippets versus their renamed/extended
implementations, and the 12-item 1.0 definition of done.

## Verification performed

- `python3 Scripts/verify_scaffold.py` → exits 0: "OK: scaffold verified; no UI, binaries, or
  Xcode projects present." (39 required files, 36 Swift, 14 models, 7 protocols)
- Brace balance: all 36 Swift files balanced (checked with a scratch script; not part of the
  committed verifier).
- `git status` clean before these doc edits; no binaries, frameworks, `.ipa`, `.xcodeproj`,
  ROMs, or cores added.
- No Swift compiler/toolchain exists here, so nothing was compiled or run on iOS. All validation
  is structural and documentation-based.

## Open decisions needing the user

| # | Decision | Options | Recommendation | Why it matters |
|---|---|---|---|---|
| 1 | Play button | Automatic with fallback / always ask / always preferred emulator | Automatic with fallback | Determines launch UX and how much fallback logic is built |
| 2 | ROM storage | Keep originals / centralized Project Retro library / both | Both, centralized copy default, originals preserved | Affects `FileStorage`, bookmarks, duplicates, storage UI |
| 3 | Emulator priorities | Delta, PPSSPP, RetroArch, DolfiniOS, Provenance, other | Confirm before integrating any core | Decides adapter vs. embedded core work and licenses |
| 4 | Essential features | Per-game selection, auto-detection, playtime, RetroAchievements, save states, controller profiles, cloud sync | Keep per-game selection, auto-detection, playtime, save states; defer RetroAchievements/cloud sync | Scopes Phase 5/6 and the 1.0 checklist |
| 5 | JIT-dependent apps the user runs | UTM, Dolphin, PlayStation/Nintendo emulators, other | Needed for iOS 26/JIT compatibility checks | Determines whether JIT launch scripts/StikDebug are required |
| 6 | Visual style | Apple-like minimal / cyberpunk / Nothing OS / Linux rice-terminal / custom experimental | Not decided; `skill.md` governs implementation | Blocks all UI work |
| 7 | Ambition | Useful / technically impressive / original / combination | Combination, useful first | Shapes scope and how much engineering risk to take |

Blocked on external inputs: `skill.md` (frontend/design), core/emulator binaries and license
review, a Mac/Xcode build machine, and GitHub credentials/repo creation (this environment has
no `gh`/auth).

## Recommended order of work

1. **Close blockers first.** Obtain `skill.md`, resolve decisions 1–7 (at minimum 1, 2, 3, 6, 7),
   and confirm which cores/emulators are approved and licensed. Decide the GitHub remote owner.
2. **Prototype 0.1 vertical slice — do this first, before any other feature.** Open app →
   3DS-inspired home → import a game file → show artwork in library → open details → switch home
   layout → force-quit/relaunch with data intact. It must work with no emulator running.
   Concrete slice: app shell/navigation + dependency container + local persistence (models,
   settings, selected layout) → document-picker import with security-scoped bookmarks/managed copy
   and SHA-256 duplicate check → library list/details with artwork → two layout presets and
   persisted selection → persistence test. No UI beyond what `skill.md` permits.
3. **Phase 1 — foundation/app shell/navigation/database/models/settings.** Finish the container,
   persistence and migrations; logging/error handling; settings storage.
4. **Phase 2 — library and file manager.** Format detection, manual additions, collections,
   favorites, sorting/filtering/search, managed storage, storage management, duplicate handling.
5. **Phase 3 — home menu/themes.** Layout engine, first 3DS layout, grid/folders/dock/multiple
   pages, widgets, declarative theme JSON, Wii and PSP/XMB presets, saved user layouts.
6. **Phase 4 — discover/source engine.** `GameSource`/`DownloadableGameSource` implementations,
   built-in and custom JSON sources, source validation, unified search, download manager with
   retry/checksum/extraction, RomM investigation.
7. **Phase 5 — emulation runtime (highest risk).** One core only, inside the real LiveContainer +
   SideStore environment on iPhone 15; video/audio/input, save states, playtime, non-JIT fallback,
   launch orchestration. Do not start this before decisions 3 and 5 and license review.
8. **Phases 6–8** — additional systems/features, music/advanced widgets, polish/release.

Definition of done for 1.0 remains the 12-item checklist in `docs/MILESTONES.md` (currently 0/12;
the scaffold satisfies none of the functional items).