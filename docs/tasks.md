# Project Retro — Task List

Status legend:

- `[ ]` todo
- `[~]` blocked by an external dependency (not started, may be ready)
- `[?]` needs user input / decision

This file is the working task list. Prototype 0.1 is the first target. Later phases are summarized so the sequence stays visible; they should be broken into issues when the repository is pushed.

## Prototype 0.1 — vertical slice

Goal from the brief: open app → 3DS-inspired home → import a game file → show artwork in library → open details → switch home layout → close/reopen without losing data.

This slice proves the foundation, file system, database, and customization engine before the riskiest subsystem (emulation). It must remain useful with no emulator running.

Status: **implemented in SwiftUI** — app shell with six tabs, 3DS/Grid home, library/details/manual metadata/collections, import with managed copies and SHA-256, local music player, JSON catalog discovery and download flow, widget editor, JSON persistence, theme JSON, layout switching, demo data, and unit-test suites. Mac/Xcode build, signing, device install, and the full acceptance test remain. See `PROJECT_STATUS.md` and `NEXT_STEPS.md`.

### Foundation and persistence

- [~] Create the Xcode app target on macOS/iOS 26, add the `ProjectRetro` folders, and configure an iPhone 15 device scheme. `project.yml` added; generation/build needs Mac + Xcode.
- [x] Composition root / dependency container: `AppContainer` wires database, file storage, network client, logger, library store, and settings store.
- [x] Local JSON persistence for games, files, collections, settings, selected layout, and selected theme. SwiftData/SQLite migrations are a later decision.
- [x] File import through the document picker: security-scoped bookmarks, copy into app-managed storage, originals untouched.
- [x] File hashing (SHA-256) and duplicate detection across imports (streaming hash).
- [ ] Folder and ZIP imports where extraction is supported; group multi-disc files into one `Game` entry. Not in 0.1.
- [x] Format detection from extension/metadata and mapping to a `ConsoleSystem`. Manual system override and metadata editing exist; external metadata matching waits for the source engine.
- [x] Local artwork/case-art attachment and metadata display (title/system/region/summary from the imported file, manual edits, artwork picker).
- [x] Playtime tracking, including a manual "mark as played" path that works without an emulator.
- [~] `SaveState` persistence exists behind the `SaveStateStore` interface (metadata and blobs), but capture/execution needs a runtime.
- [x] Unit tests for duplicate import, layout presets, settings JSON, and save states. An on-device terminate/relaunch persistence test remains for the acceptance run.
- [x] Error/empty states and basic recovery for unreadable bookmarks/failed copies. Full error-handling polish remains.

### UI and customization

- [x] App shell and tab/modal navigation (Home, Library, Discover, Music, Emulator, Settings).
- [x] Library list and game details with artwork/placeholder, file list, actions, and empty/error states.
- [x] First 3DS-inspired home: header/clock, category pills, featured game, grid, and 13 widget cards with a persisted add/remove/reorder editor.
- [x] Layout switching (3DS and Grid presets) with persisted selection.
- [~] Widget framework: 13 kinds, layout defaults, and editor exist; drag-and-drop and arbitrary layout/custom pages are later.
- [x] Theme selection with declarative JSON manifests; no hardcoded visual values in views.
- [~] Accessibility labels, Dynamic Type/reduction support, and focus order: some support in the views; a full audit is later.
- [x] First-run/empty state that explains importing a legally owned game.

### Prototype acceptance test

- [~] Import a legally obtained game file, see it in the library with artwork, open details, switch home layout, force-quit, relaunch, and confirm everything is intact. Needs Mac/Xcode build, signing, and the iPhone 15/LiveContainer run.

## Phase 1 — Foundation, app shell, navigation, database, models, settings

- [ ] Finalize module boundaries and service protocols; SwiftUI never touches cores, sources, or file storage directly.
- [ ] Implement the database layer and migrations; define model relationships and identity rules (game vs. files vs. discs/regions).
- [ ] Implement settings storage: appearance, themes, sources, storage, plugins, configuration.
- [ ] Implement logging, error handling, and crash-safe writes.
- [ ] Implement the app shell, navigation, and dependency injection.
- [ ] Add unit tests for models, identity/dedup rules, and settings persistence.
- [ ] Deliverable: functioning native app with navigation and persistent data.
- [ ] Completion test: close/reopen; settings, collections, and library data remain intact.

## Phase 2 — Library and file manager

- [ ] Document-picker import, folder import, ZIP extraction where supported.
- [ ] Format detection, manual additions, system mapping, duplicate detection by hash.
- [ ] Metadata/artwork display, collections, favorites, sorting/filtering/search.
- [ ] Managed storage and storage-management UI; original-file handling per the ROM-location decision.
- [ ] Deliverable: a usable game library even without an emulator.
- [ ] Completion test: import a legally obtained game, identify it, organize it, relaunch, and find it again.

## Phase 3 — Home menu and themes

- [ ] Layout engine with presets: 3DS, Wii, PSP/XMB, Vita, Grid, Custom.
- [ ] First 3DS-inspired layout; grid, folders, dock, multiple pages, reordering/resizing/hiding/adding widgets.
- [ ] Drag-and-drop games/folders, icon packs, backgrounds, transitions/sound effects where performance allows.
- [ ] Declarative theme JSON engine (colors, typography, icons, assets) separate from layout structure.
- [ ] Save user-defined layouts; support per-layout grid sizes/spacing.
- [ ] Deliverable: the first version that actually feels like Project Retro.
- [ ] Completion test: switch layouts without losing game organization or widget configuration.

All UI work in this phase is blocked until `skill.md` is provided.

## Phase 4 — Discover and source engine

- [ ] Implement `GameSource`, `DownloadableGameSource`, capabilities/permission model (metadata, artwork, download, license, trust level), and `SourceManager`.
- [ ] Built-in catalog format, custom JSON sources, source validation, and source discovery.
- [ ] Unified search across enabled sources, game detail pages, authorized downloads.
- [x] Download manager: jobs, progress, cancellation/retry, checksum verification, duplicate detection, and archive-failure messaging; extraction/validation is not implemented.
- [ ] Investigate RomM integration (personal library) and RSS/Atom/homebrew repo adapters.
- [ ] Deliverable: functional discovery with built-in and user-configured sources.
- [ ] Completion test: search multiple catalogs, open a result, and import an authorized download into the library.

Source adapters must implement the site's actual structure; a bare URL is not a source. No scraping of piracy sites or unauthorized ROM redistribution.

## Phase 5 — Emulation runtime (most difficult)

- [x] Record the candidate emulator list, published licenses, integration mode, a 19-system coverage matrix, and per-system play-requirements on About and in `docs/CORES.md` / `docs/PLAY_REQUIREMENTS.md`; no binaries or embedded runtime yet.
- [x] Add a companion handoff adapter for installed Manic Emu (and a MeloNX adapter stub), plus About/docs notes. This hands a user file to the app; it is not an embedded emulator.
- [ ] Embed Manic Emu: obtain source/framework export, resolve AGPL/combined-work and redistribution gates, add a runtime adapter, and register it in CoreManager.
- [ ] Integrate one core; build video rendering, audio output, input mapping.
- [ ] Implement pause/resume/reset/stop, save files, and save states.
- [ ] Measure performance/memory; test JIT requirements in the real sideloaded environment; provide a non-JIT fallback.
- [ ] Implement launch orchestration: direct launch when supported, fall back to document handoff; warn when the emulator is missing or incapable.
- [ ] Deliverable: one console working completely inside Project Retro.
- [ ] Completion test: launch a supported game, play, save progress, close, and restore.

This phase requires a Mac/Xcode build, a real iPhone 15, LiveContainer + SideStore, and a licensed/embeddable core. No core binaries are vendored in this scaffold.

## Phase 6 — Additional systems and emulation features

- [ ] Add additional compatible cores and per-core configuration.
- [ ] Per-game configuration with inheritance: global defaults → platform profile → emulator profile → game override; send only supported settings.
- [ ] Controller profiles, multi-disc handling, graphics/audio settings, save-state compatibility/backups.
- [ ] Deliverable: a multi-system emulator frontend with consistent controls and save management.

## Phase 7 — Music and advanced widgets

- [ ] Local music player, playlists, artwork, background audio, mini-player, supported external integrations.
- [ ] Playtime/achievement widgets; coordinate music with emulation.
- [ ] Deliverable: a complete gaming dashboard with music.

## Phase 8 — Polish and release preparation

- [ ] Optimize animations/scrolling; improve battery/memory; add crash recovery.
- [ ] Test downloads under poor connectivity, multiple screen sizes, and the sideloading environment.
- [ ] Review third-party licenses; add accessibility; document custom sources/theme formats.
- [ ] Deliverable: 1.0 release candidate.

## 1.0 definition of done (start at 0/12)

- [ ] 0/12 Native iOS application with persistent local data
- [ ] 0/12 Multiple selectable home-menu layouts
- [ ] 0/12 Customizable themes, icons, folders, and widgets
- [ ] 0/12 Game library with metadata and artwork
- [ ] 0/12 Import games through the iOS file picker
- [ ] 0/12 Embedded emulator core(s) working inside the app
- [ ] 0/12 Save files, save states, and playtime tracking
- [ ] 0/12 Built-in and custom game catalog sources
- [ ] 0/12 Unified discovery and authorized download workflow
- [ ] 0/12 Local music player with playlists
- [ ] 0/12 Background audio where supported
- [ ] 0/12 Reliable behavior in the intended sideloading environment

## Open decisions — need user input

| # | Decision | Options | Recommendation | Status |
|---|---|---|---|---|
| 1 | Play button behavior | Automatic with fallback / always ask / always preferred emulator | Automatic with fallback | `[x]` resolved |
| 2 | ROM storage | Keep original locations / centralized Project Retro library / both | Both, with centralized copy as default and originals preserved | `[x]` resolved |
| 3 | Emulator priorities | Manic Emu, MeloNX, Delta, PPSSPP, RetroArch, DolfiniOS, Provenance, other | Manic Emu first for embedded integration; MeloNX is the named Switch candidate after that. Delta remains the smaller fallback/vertical slice. | `[x]` resolved for the next step |
| 4 | Essential features | Per-game emulator selection, automatic detection, playtime, RetroAchievements, save states, controller profiles, cloud sync | Keep per-game selection, auto-detection, playtime, save states; defer RetroAchievements/cloud sync | `[x]` resolved |
| 5 | JIT-dependent apps the user runs | UTM, Dolphin, PlayStation/Nintendo emulators, other | Needed for iOS 26/JIT compatibility checks | `[?]` needs input |
| 6 | Visual style | Apple-like minimal / cyberpunk / Nothing OS / Linux rice-terminal / custom experimental | Loud; Midnight default, Paper alternate | `[x]` resolved in design.md |
| 7 | Ambition | Useful / technically impressive / original / combination | Combination, useful first | `[x]` resolved |
| 8 | Frontend design skill | Pending `skill.md` | Provided/absorbed: Parts 0–4 + Part 5 (Swift Testing/XCUITest) added | `[x]` resolved |
| 9 | Core/emulator binaries and licenses | Which cores to bundle, license/toolchain constraints | Candidate licenses, a 19-system coverage matrix, and per-system play-requirements are recorded on About and in `docs/CORES.md` / `docs/PLAY_REQUIREMENTS.md` / `docs/LICENSING.md`; no binaries and no integration yet. Human must approve/license review. | `[~]` blocked |
| 10 | GitHub repository | Create/push `Project-Retro` | Pushed through `3447532` to public `carloshanauer25-bit/Project-Retro` (`origin/main`) | `[x]` done |

## Blocked / waiting on

- Mac + Xcode — required to generate/build/sign the app and run it on the iPhone 15 inside LiveContainer + SideStore.
- Core/emulator binaries and license review — candidate licenses (including Manic Emu and MeloNX), a 19-system coverage matrix, and per-system play-requirements are recorded, but no binaries/integration; required before real emulation. Manic’s embedded target needs a source/build/framework export and AGPL/combined-work review, not just a downloaded `.app`.
- GitHub — done: `150e793` is pushed to public `carloshanauer25-bit/Project-Retro` on `origin/main`; `gh` 2.107 is logged in as `carloshanauer25-bit`.
- Emulator priorities (3) are resolved for the next step: Manic Emu first for embedded integration, MeloNX as the named Switch candidate afterward. Delta remains a smaller fallback. JIT-dependent apps (5) still need user input before Phase 5.

## Notes

- Prototype 0.1 UI, persistence, import, themes, layouts, and unit tests are implemented in Swift/SwiftUI; the app has not been compiled or run on iOS.
- No emulation runtime is implemented; only interfaces/protocols exist.
- No emulator binaries, cores, ROMs, or copyrighted content are included.
- Keep the repository Linux-friendly for editing and automated checks; treat macOS/Xcode as the build machine.