# Project Retro — Architecture Notes

## 1. Product shape

Project Retro is one native iOS app that behaves like a dedicated gaming console: a customizable home menu, a game library, discovery sources, an embedded emulation platform, a local music player, and an in-app widget framework.

It is not a collection of separately installed emulator apps, and it cannot replace the Home Screen or install other apps. Cores are bundled/integrated where possible; the current Manic target is embedded Manic Emu, while a full emulator app would otherwise be launched through an `EmulatorAdapter` and a file handoff. Either way, where a core or emulator app cannot run, the rest of the app must still work.

**Principles:** native first (SwiftUI/AVFoundation/FileManager), modular (consoles, cores, sources, themes, widgets, music are separate modules), local-first (offline library/settings, no account required, no telemetry by default), extensible (new sources/systems without rewrites), and declarative customization (layout presets control structure; theme JSON controls appearance; they combine independently).

### Embedded Manic Emu target

The current Manic target is embedded Manic Emu, not a separate-app handoff. Embedding means forking/merging Manic source into Project Retro or linking a Manic-built framework/library that can run offscreen. It is not bundling Manic’s `.app` and opening it: iOS cannot host another app’s UI inside Project Retro. `CoreCatalog.manicemu` remains `isBundled: false`; `CoreRegistryManager.makeRuntime` still throws `emulatorUnavailable`; and no Manic binary, core, or framework is vendored. A companion handoff adapter exists as a fallback, but it is not embedding.

Before any binary is added, the acceptance gates and license/AGPL review in `docs/EMBEDDED_MANIC.md` must be satisfied. A fork/merge or link-framework build is a combined work; AGPL-3.0 source/relinking/copyleft obligations may apply. Manic’s freemium/App Store conditions and Apple’s rules still apply. No firmware/keys/ROMs are bundled.

## 2. Module map

```text
ProjectRetro/
├── App/            app entry (later), composition root, dependency container, app configuration
├── Core/           errors, logging, networking, file storage, database, domain models
├── Features/       Home, Library, Discover, Emulator, Music, Widgets, Settings
│                   (IDs only; no view models or UI until skill.md arrives)
├── Emulation/      CoreAPI (model/runtime/adapter), CoreManager, Runtime, SaveStates, Cores
├── Sources/        SourceAPI (models/protocols/manager), BuiltIn, Custom, Parsers
├── Themes/         ThemeEngine (Theme), LayoutEngine (HomeLayout), Presets, DefaultThemes
├── Resources/      Assets.xcassets, DefaultSources, DefaultThemes
└── Tests/          UnitTests, IntegrationTests
```

Suggested future Swift Package targets: `ProjectRetroCore`, `ProjectRetroEmulation`, `ProjectRetroSources`, `ProjectRetroThemes`, `ProjectRetroFeatures`, `ProjectRetroApp`. Keep modules internal until a real boundary needs isolation. The brief notes that not every folder needs to exist immediately.

**Dependency direction:** `App` → `Features` → `Emulation`/`Sources`/`Themes` → `Core`. SwiftUI must never import or call a native core library, a source provider, or file storage directly; those sit behind protocols. Features may depend on models and protocols, not implementations.

## 3. Domain models and relationships

| Model | Purpose | Key fields |
|---|---|---|
| `Game` | A title in the library | id, title, systemID, artwork, summary, region, favorite, playtime, last played, file IDs |
| `GameFile` | One imported/original file (or extracted disc) | id, gameID, URL/bookmark, format, size, checksum, managed-copy flag |
| `ConsoleSystem` | Platform/system definition | id, name, supported formats, compatible core IDs |
| `EmulatorCore` | Core/emulator backend registry entry | id, name, version, supported systems, license, capabilities |
| `PlaySession` | A play session / playtime record | id, gameID, start/end, duration, coreID |
| `SaveState` | Save-state metadata | id, gameID, coreID, timestamp, file location/size, autosave flag |
| `GameCollection` | Named collection/folder of games | id, name, sort order, game IDs |
| `Source` | Configured discovery source | id, name, URL, type, enabled |
| `Download` | Download job | id, source/game references, destination, progress, status, retry count, checksum |
| `Theme` | Declarative theme manifest | id, name, version, author, built-in flag, manifest URL/asset folder |
| `HomeLayout` | Home layout structure | id, name, kind, grid, widget placements, icon placements |
| `Playlist` | Music playlist | id, name, ordered track IDs |
| `Track` | Music track reference | id, file URL, metadata, artwork, duration |

Important identity rules:

- Game identity and game files are separate. One game can have multiple files, versions, discs, or regions, and can exist before any file is imported.
- Multi-disc games are grouped into one `Game` with multiple `GameFile` entries.
- Duplicates are detected by content hash, not filename.
- `Game.systemID` references `ConsoleSystem.id`; `EmulatorCore.supportedSystems` uses system IDs.
- `SaveState` and `PlaySession` reference `gameID` and, where relevant, `emulatorCoreID`.
- `Download` may reference a source game before a local `Game` exists; extraction/validation is a separate step from download completion.

## 4. Service boundaries

Protocols live next to the modules they belong to. SwiftUI observes view models; view models call services; services implement persistence/networking/emulation.

- `Core/Database/Database.swift` — persistence boundary (SwiftData or SQLite, TBD).
- `Core/Storage/FileStorage.swift` — document picker/security-scoped bookmarks, managed copies, resolution, deletion.
- `Core/Networking/NetworkClient.swift` — URLSession/async-await boundary.
- `Core/Logging/RetroLogger.swift` — structured logging boundary.
- `Emulation/CoreAPI/EmulatorCoreRuntime.swift` — execution interface for one core (initialize, load, frame, reset, stop, save/load state).
- `Emulation/CoreAPI/EmulatorAdapter.swift` — per-emulator launch capability/orchestration (URL scheme, document handoff, share extension, manual launch).
- `Emulation/CoreManager/CoreManager.swift` — core discovery/registration/runtime construction.
- `Emulation/SaveStates/SaveStateStore.swift` — save-state metadata and blob storage.
- `Sources/SourceAPI/GameSource.swift` — search/details adapter.
- `Sources/SourceAPI/DownloadableGameSource.swift` — adds download URL resolution.
- `Sources/SourceAPI/SourceManager.swift` — enabled sources, search fan-out, source lifecycle.

### Emulator runtime interface

The brief's conceptual `EmulatorCore` protocol is implemented as `EmulatorCoreRuntime` to avoid a name collision with the `EmulatorCore` registry model:

```swift
public protocol EmulatorCoreRuntime: AnyObject {
    var identifier: String { get }
    var supportedSystems: [String] { get }
    func initialize() throws
    func loadGame(from url: URL) throws
    func runFrame()
    func reset()
    func stop()
    func saveState() throws -> Data
    func loadState(_ data: Data) throws
}
```

Real C/C++ cores need adapters; exact functions may differ. The app never calls a core library directly — `CoreManager` produces a runtime, and Features only see protocols/values.

### Emulator adapter and launch

Each emulator/core has its own adapter because launch mechanisms differ:

- custom URL scheme (must not be assumed to grant file access; iOS sandbox complicates it)
- document handoff via document picker/file sharing
- share extension
- manual launch (open emulator, user selects the game)

Preferred behavior: try direct launch when supported, fall back to document handoff. Warn when an emulator is not installed or cannot launch that game. Per-game configuration is stored by Project Retro, but only settings the emulator actually supports are sent; do not pretend to change remote emulator graphics without an API.

Launch configuration inheritance: global defaults → platform profile → emulator profile → game override. The app stores preferences; capability gaps are surfaced, not silently ignored.

### JIT and sandbox

JIT availability is constrained. iOS 26 + A15-and-newer may need JIT launch scripts; StikDebug inside LiveContainer is the recommended handoff (LiveContainer 3.7.0+). Provide a non-JIT fallback and test each core in the real LiveContainer + SideStore environment. Managed games/saves live in the app container; other apps' files are private. Background execution is limited — persist sessions/downloads safely.

## 5. Sources and downloads

Sources are adapters, not URLs: JSON catalog, REST API, RSS/Atom, RomM (personal library), homebrew repo, custom plugin. An adapter must know the site's structure. `SourceCapabilities` records metadata access, artwork access, download capability, declared license, and verification/trust level. Metadata claims are unverified until checked; only owned/authorized content is supported (homebrew, public domain, freely licensed, otherwise authorized). No scraping piracy sites or redistributing unauthorized ROMs.

Downloads are separate jobs with progress, cancellation/retry, checksum verification, duplicate detection, and archive-failure messaging. Downloaded ≠ playable until extracted/validated; `DownloadStatus` includes queued/downloading/paused/verifying/extracting/completed/failed/cancelled.

## 6. Themes and layouts

Theme config is declarative JSON, not hardcoded views. `Theme` is a manifest reference; the manifest carries colors, typography, icons, and assets. Layout presets control structure (`HomeLayout`: kind, grid, widget placements, icon placements); themes control appearance. They can be combined. Two presets are implemented in 0.1 (3DS and Grid); more presets and user customization are later.

Widget types (from the brief): Now Playing, Recently Played, Continue Playing, Achievements, Playtime, Game Spotlight, Downloads, Clock, Calendar, Image/GIF, Web (sandboxed WKWebView), Source Discovery, Library Stats. These are in-app widgets, not WidgetKit. Keep the widget engine and source engine independent: a Discover widget asks the source manager for data and contains no scraping/network implementation.

## 7. Build, signing, and environment

- Swift + SwiftUI; MVVM + modular services; SwiftData or SQLite (TBD); FileManager + document picker/security-scoped bookmarks; URLSession + async/await; Nuke or custom image cache (TBD); AVFoundation for audio; native C/C++ cores bridged to Swift; Codable JSON configuration; XCTest.
- macOS + Xcode (iOS 26) is the build/sign machine; iPhone 15 for device tests; SideStore/LiveContainer 3.7.x + StikDebug for free signing/JIT.
- Linux is used for editing and automated checks only. This repo commits no `.xcodeproj`, `.ipa`, certificates, or provisioning profiles; no valid Xcode project can be generated here. A `Package.swift` is not used because this is an app target.
- First experiment: a tiny SwiftUI app that imports a game file and runs one selected core, to expose compatibility risks early.

## 8. Deliberate deviations / notes

- `EmulatorCoreRuntime` is used instead of a protocol named `EmulatorCore` to avoid colliding with the `EmulatorCore` data model.
- `GameSource` includes a `capabilities` requirement to realize the brief's source permission/capability model.
- The app target/Xcode project is not committed; the source tree is the portable deliverable.
- The 0.1 slice includes SwiftUI UI, JSON persistence, imports with managed copies/SHA-256, local music playback, the JSON catalog/download flow, a 13-kind widget framework with editor, manual metadata/collections editing, theme JSON, layout presets, a candidate emulator registry with published licenses, and a system-coverage matrix of candidate emulator families; emulation runtime/cores and site-specific adapters/extraction remain.

## 9. Deferred work

UI/screens/themes/layouts: the 0.1 slice includes six tabs, Home, Library/Details, Settings, Music, Discover, theme JSON, a 13-kind widget framework with editor, manual metadata/collections editing, and 3DS/Grid presets; emulation runtime/cores, site-specific adapters/extraction, advanced widgets/layout customization beyond add/remove/reorder, packaging/project generation, GitHub remote/push, and all decisions listed in `docs/tasks.md` remain.