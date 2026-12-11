# Project Retro

A native iOS app that turns an iPhone into a dedicated gaming console / home-menu system: a customizable console dashboard, a game library with metadata and artwork, configurable discovery sources, an embedded emulation platform, a local music player, and an in-app widget framework.

Project Retro is one app, not a collection of emulator apps. Cores and emulator apps sit behind service interfaces so the library, home menu, and settings remain useful even when a core cannot run on a device.

**Status: Prototype 0.1 vertical slice implemented in SwiftUI.** The app shell, 3DS-style home, library, game details, import flow, local music player, JSON catalog discovery/downloads, widget editor, JSON persistence, layout switching, theme JSON, and unit-test suites are in the repo. The About page records seven emulator candidates with published licenses, including Manic Emu, a 19-system coverage matrix, and a per-system “what you still need to play” checklist. It has **not** been compiled, signed, or run on iOS: this container has no Swift/Xcode toolchain. Build and testing happen on a Mac with Xcode and an iPhone 15 inside LiveContainer + SideStore.

## What is in the 0.1 slice

- App shell with Home, Library, Discover, Music, Emulator, and Settings tabs.
- 3DS-style home: header/clock, category pills, featured game, game grid, and 13 widget kinds with an add/remove/reorder editor. A second dense Grid preset.
- Library with search, favorites filter, cards, and game details with artwork, file list, case-art attachment, manual system/metadata editing, collections, manual playtime, and removal.
- Document-picker import with security-scoped bookmarks, managed copy, SHA-256 duplicate detection, and format-to-system mapping.
- JSON persistence for games, files, settings, selected layout, selected theme, music, playlists, save-state metadata, and sources; demo content is seeded once on first launch.
- Declarative theme JSON (`midnight.json`, `paper.json`) and two layout presets (`nintendo3ds`, `grid`).
- Local music playback with playlists, import, Now Playing info, and auto-next; JSON catalog search/download with checksum verification, cancellation, and retry.
- Unit tests for duplicate imports, layout presets, settings JSON round-trips, and save states.

Not implemented in 0.1: emulation cores/runtime, site-specific source adapters/extraction, save-state capture/execution, advanced widgets/layout customization beyond add/remove/reorder, ZIP/folder imports, multi-disc grouping, external metadata matching, iCloud/RetroAchievements sync, and the in-app store.

## Repository layout

```text
Project-Retro/
├── design.md                       locked visual direction (genre, tokens, two passes, states)
├── project.yml                     XcodeGen spec for the iOS app + unit-test target
├── ProjectRetro/
│   ├── App/                        app entry, dependency container, root tabs
│   ├── Core/                       storage, checksum, logging, networking, models, stores, downloads
│   ├── Features/                   Home, Library, Settings, Discover, Music, Widgets screens
│   ├── Emulation/                  core/runtime/adapter interfaces, save-state store/UI
│   ├── Sources/                    Source API interfaces, JSON catalog adapter
│   ├── Themes/                     theme model/tokens/catalog, layout model/presets
│   ├── Resources/                  asset catalog, default theme JSON, placeholder READMEs
│   └── Tests/UnitTests/            Swift Testing tests
├── docs/                           architecture, milestones, task list, licensing notes
├── Scripts/                        structural verifier (no iOS build)
└── README.md
```

## Build and signing prerequisites

Project Retro targets iOS 26 on an iPhone 15 (A16). This Linux container can edit and check Swift source, but it cannot compile or sign an iOS app.

On the build machine:

- macOS with Xcode (iOS 26 SDK) and command-line tools.
- An Apple ID / free account or paid developer account, depending on the signing workflow.
- An iPhone 15 for real-device tests. Simulators do not exercise LiveContainer or JIT behavior.

The repo includes `project.yml` for XcodeGen. Either install XcodeGen (`brew install xcodegen`) and run `xcodegen generate`, or create an Xcode project manually and add the `ProjectRetro` folders to an iOS 26 app target with the unit-test target. The spec includes the app target, the unit-test target, and the bundled default theme JSON.

Sideloading workflow (no paid Apple Developer account):

1. Install LiveContainer 3.7.x and SideStore on the iPhone.
2. Use SideStore to generate signing identities and import the pairing file.
3. Build and sign the app on macOS with Xcode (or a remote macOS build environment) using those credentials.
4. Install the IPA through LiveContainer as a guest app.
5. For apps that require JIT, use StikDebug inside LiveContainer (LiveContainer 3.7.0+ supports the JIT handoff) or the documented iOS 26 + A15-and-newer JIT launch scripts.
6. Test inside the actual LiveContainer + SideStore environment, not just a simulator.

Known constraints:

- LiveContainer guest apps are not fully isolated; extensions and remote push notifications are not normally supported.
- The app cannot replace the Home Screen or install other apps. Emulation must be bundled/integrated.
- Background execution is limited. Persist sessions and downloads safely.

This repository does not commit an Xcode project, `.ipa`, certificates, or provisioning profiles. `project.yml` is the project generator spec; an actual `.xcodeproj` must be generated on the Mac.

## Verify the prototype (Linux)

```bash
python3 Scripts/verify_scaffold.py
```

Checks required files, the design lock, SwiftUI entry points, theme JSON, brace balance, models/protocols, and the absence of build/emulator binaries. It does **not** compile or run the app.

## Documentation

- [design.md](design.md) — genre Loud, color/type/spacing/motion rules, Empty/Error/Win states, Pass 1 wireframes, Pass 2 critique.
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — modules, data models, service boundaries, emulation/source design, iOS constraints.
- [docs/MILESTONES.md](docs/MILESTONES.md) — phases, 1.0 checklist, risks.
- [docs/tasks.md](docs/tasks.md) — task statuses, decisions, blocked work.
- [docs/PLAY_REQUIREMENTS.md](docs/PLAY_REQUIREMENTS.md) — per-system checklist of what is still needed before play.
- [docs/CORES.md](docs/CORES.md) — candidate core/emulator registry and 19-system coverage matrix (documentation only, no binaries).
- [docs/EMBEDDED_MANIC.md](docs/EMBEDDED_MANIC.md) — embedding requirements, blocked state, and acceptance gates for Manic Emu.
- [docs/LICENSING.md](docs/LICENSING.md) — third-party/core licensing and game-content rules.

## Deliberately not implemented

- Emulation runtime, cores, save-state execution, input/audio/video rendering (interfaces and save-state storage/UI exist).
- Site-specific source adapters, extraction, metadata matching, and the in-app store (JSON catalog/download flow exists).
- Emulator/core binaries, ROMs, or copyrighted content.
- Advanced widget customization, user-defined layouts, ZIP/folder imports, multi-disc grouping, and store features.

## Open decisions

See [docs/tasks.md](docs/tasks.md). Remaining: JIT-dependent apps the user runs (5) and core/emulator binaries and integration (9). Emulator priorities (3) are recorded: Manic Emu first for embedded integration, MeloNX for Switch after; Delta remains a smaller fallback. The seven emulator candidates and their published licenses, including Manic Emu and MeloNX, plus a 19-system coverage matrix and per-system play-requirements checklist, now appear on the About page and in `docs/CORES.md`, `docs/PLAY_REQUIREMENTS.md`, and `docs/LICENSING.md`; Manic’s embedded build, AGPL review, and acceptance gates are in `docs/EMBEDDED_MANIC.md`. No binaries, cores, or ROMs are bundled. GitHub is done: `150e793` is pushed to public `carloshanauer25-bit/Project-Retro` on `origin/main`. Play behavior, ROM storage, essential features, visual style, ambition, and the frontend design skill are resolved in the requirements/design lock; manual metadata editing, collections, local music playback, and JSON catalog/downloads are built in 0.1.

## License

Open source from the start, per the project vision. The specific license has not been chosen yet; add a `LICENSE` before the first public release. Third-party emulator candidates have their own published licenses, recorded on the About page and in `docs/LICENSING.md`; no emulator binaries, cores, or ROMs are bundled.