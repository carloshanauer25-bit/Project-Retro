# Project Retro — Task List

Status legend:

- `[ ]` todo
- `[~]` blocked by an external dependency (not started, may be ready)
- `[?]` needs user input / decision

This file is the working task list. Prototype 0.1 is the first target. Later phases are summarized so the sequence stays visible; they should be broken into issues when the repository is pushed.

## Prototype 0.1 — vertical slice

Goal from the brief: open app → 3DS-inspired home → import a game file → show artwork in library → open details → switch home layout → close/reopen without losing data.

This slice proves the foundation, file system, database, and customization engine before the riskiest subsystem (emulation). It must remain useful with no emulator running.

### Foundation and persistence (not UI-dependent)

- [ ] Create the Xcode app target on macOS/iOS 26, add the `ProjectRetro` folders, and configure a iPhone 15 device scheme. `[~]` needs Mac + Xcode
- [ ] Define the composition root / dependency container and wire `Database`, `FileStorage`, `NetworkClient`, and `RetroLogger` implementations. `[~]` needs the app target
- [ ] Implement local persistence (SwiftData or SQLite) for `Game`, `GameFile`, `ConsoleSystem`, `PlaySession`, `SaveState`, `GameCollection`, `Source`, `Download`, `Theme`, `HomeLayout`, `Playlist`, and `Track`.
- [ ] Implement file import through the document picker: security-scoped bookmarks, copy into app-managed storage, preserve original files unless explicitly managed.
- [ ] Implement file hashing (SHA-256) and duplicate detection across imports.
- [ ] Implement folder and ZIP imports where extraction is supported; group multi-disc files into one `Game` entry.
- [ ] Implement format detection from extension/metadata and map to a `ConsoleSystem`; allow manual system override.
- [ ] Implement local artwork import and manual metadata editing (title, system, region, summary). External metadata matching waits for the source engine.
- [ ] Implement play-session/playtime tracking, including a manual "mark as played" path that works without an emulator.
- [ ] Implement `SaveState` persistence behind the `SaveStateStore` interface (no runtime yet).
- [ ] Add persistence tests: import → terminate app → relaunch → game, file, artwork, layout, and settings still present.
- [ ] Add error/empty states and a recovery path for unreadable bookmarks or failed copies.

### UI and customization (blocked: pending `skill.md` governs all frontend/design work)

- [ ] Build the app shell and tab/modal navigation. `[~]` skill.md
- [ ] Build the library list and game details screen with artwork. `[~]` skill.md
- [ ] Build the first 3DS-inspired home layout with icons/folders and a dock. `[~]` skill.md
- [ ] Implement layout switching (at least a second layout preset) and persist the selected layout. `[~]` skill.md
- [ ] Add widget slots/framework hooks (now playing, recently played, continue playing, etc. as data/placement first). `[~]` skill.md
- [ ] Add theme selection with declarative JSON manifests; no hardcoded visual values in views. `[~]` skill.md
- [ ] Add accessibility labels, Dynamic Type/reduction support, and focus order once screens exist. `[~]` skill.md
- [ ] Add a first-run/empty state that explains importing a legally owned game. `[~]` skill.md

### Prototype acceptance test

- [ ] Import a legally obtained game file, see it in the library with artwork, open details, switch home layout, force-quit, relaunch, and confirm everything is intact.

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
- [ ] Download manager: jobs, pause/resume where supported, progress, retry, checksum verification, duplicate detection, storage management, extraction/validation.
- [ ] Investigate RomM integration (personal library) and RSS/Atom/homebrew repo adapters.
- [ ] Deliverable: functional discovery with built-in and user-configured sources.
- [ ] Completion test: search multiple catalogs, open a result, and import an authorized download into the library.

Source adapters must implement the site's actual structure; a bare URL is not a source. No scraping of piracy sites or unauthorized ROM redistribution.

## Phase 5 — Emulation runtime (most difficult)

- [ ] Establish the core runtime/adapter interfaces and core registry.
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
| 1 | Play button behavior | Automatic with fallback / always ask / always preferred emulator | Automatic with fallback | `[?]` needs input |
| 2 | ROM storage | Keep original locations / centralized Project Retro library / both | Both, with centralized copy as default and originals preserved | `[?]` needs input |
| 3 | Emulator priorities | Delta, PPSSPP, RetroArch, DolfiniOS, Provenance, other | Confirm before integrating any core | `[?]` needs input |
| 4 | Essential features | Per-game emulator selection, automatic detection, playtime, RetroAchievements, save states, controller profiles, cloud sync | Keep per-game selection, auto-detection, playtime, save states; defer RetroAchievements/cloud sync | `[?]` needs input |
| 5 | JIT-dependent apps the user runs | UTM, Dolphin, PlayStation/Nintendo emulators, other | Needed for iOS 26/JIT compatibility checks | `[?]` needs input |
| 6 | Visual style | Apple-like minimal / cyberpunk / Nothing OS / Linux rice-terminal / custom experimental | Not decided; `skill.md` governs implementation | `[?]` needs input |
| 7 | Ambition | Useful / technically impressive / original / combination | Combination, useful first | `[?]` needs input |
| 8 | Frontend design skill | Pending `skill.md` | Must be provided before any UI work | `[?]` blocked |
| 9 | Core/emulator binaries and licenses | Which cores to bundle, license/toolchain constraints | Human must provide/approve; no copyrighted content | `[?]` blocked |
| 10 | GitHub repository | Create/push `Project-Retro` | Human has permission; environment has no `gh`/auth | `[?]` needs human action |

## Blocked / waiting on

- `skill.md` — required before any UI, screens, themes, layouts, or visual design.
- Mac + Xcode — required to compile, sign, and run on iPhone 15.
- Core/emulator binaries and license review — required before any real emulation.
- GitHub credentials/repo creation — `gh` is not installed and there is no GitHub authentication in this environment; the scaffold is local-only.

## Notes

- No UI, theme, layout, or visual design has been implemented in this scaffold.
- No emulation runtime is implemented; only interfaces/protocols exist.
- No emulator binaries, cores, ROMs, or copyrighted content are included.
- Keep the repository Linux-friendly for editing and automated checks; treat macOS/Xcode as the build machine.