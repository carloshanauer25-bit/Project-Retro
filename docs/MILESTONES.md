# Project Retro — Milestones

Phase plan derived from the project brief. Each phase has a deliverable and a completion test. Prototype 0.1 is the immediate target; phases 1–8 are the longer roadmap.

## Prototype 0.1 — vertical slice

**Scope:** open app → 3DS-inspired home → import a game file → show artwork in library → open details → switch home layout → close/reopen without losing data.

**Purpose:** prove the application foundation, file system, database, and customization engine before tackling emulation. It must work with no emulator running.

**Blocked on:** `skill.md` for all UI/layout/theme design; Mac/Xcode to build and run.

**Exit criteria:** a built, installed app where a legally imported game survives a full app termination and the selected home layout persists.

## Phase 1 — Foundation, app shell, navigation, database, models, settings

- Establish module structure and service boundaries.
- Implement the database and local configuration storage.
- Create game, system, and collection models; define identity and relationships.
- Implement logging and error handling.
- Create the initial settings screen.
- **Deliverable:** functioning native app with navigation and persistent data.
- **Completion test:** close/reopen; settings, collections, and library data remain intact.

## Phase 2 — Library and file manager

- Import games through the document picker; detect supported formats; add games manually.
- Display cover artwork and metadata; create collections and favorites.
- Add sorting, filtering, and search; implement managed storage and duplicate detection.
- **Deliverable:** a usable game library, even without an emulator.
- **Completion test:** import a legally obtained game file, identify it, organize it, close the app, and find it again.

## Phase 3 — Home menu and themes

- Build the layout engine; implement the first 3DS-inspired layout.
- Add grid, folders, dock, and multiple pages; add widgets and customization.
- Implement declarative theme configuration; add Wii and PSP/XMB-inspired layouts.
- Save user-defined layouts.
- **Deliverable:** the first version that actually feels like Project Retro.
- **Completion test:** switch between layouts without losing game organization or widget configuration.

## Phase 4 — Discover and source engine

- Implement the source interface, built-in catalog format, custom JSON sources, and source validation.
- Add global search, game detail pages, authorized download support, and the download manager.
- Investigate RomM integration.
- **Deliverable:** a functional discovery store with built-in and user-configured sources.
- **Completion test:** search multiple enabled catalogs, open a result, and import an authorized download into the library.

## Phase 5 — Emulation runtime (most difficult)

- Establish the common core interface; integrate the first core.
- Build video rendering, audio output, and input mapping.
- Add pause/resume/reset/stop, save files, and save states.
- Measure performance/memory; test JIT requirements in the actual sideloaded environment; provide a non-JIT fallback.
- **Deliverable:** one console working completely inside Project Retro.
- **Completion test:** launch a supported game, play it, save progress, close the app, and restore the game.

## Phase 6 — Additional systems and emulation features

- Add additional compatible cores; build per-core configuration.
- Add controller profiles, multi-disc handling, graphics/audio settings, and per-game overrides.
- Improve save-state compatibility and backups.
- **Deliverable:** a multi-system emulator frontend with consistent controls and save management.

## Phase 7 — Music and advanced widgets

- Implement the local music player, playlists, artwork, and background audio.
- Build the mini-player; add supported external music integrations.
- Add playtime/achievement widgets; coordinate music with emulation.
- **Deliverable:** a complete gaming dashboard with music.

## Phase 8 — Polish and release preparation

- Optimize animations/scrolling; improve battery/memory; add crash recovery.
- Test downloads under poor connectivity; test different iPhone screen sizes.
- Review third-party licenses; add accessibility; document custom sources and theme formats.
- **Deliverable:** 1.0 release candidate.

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

## Risks and constraints

- **Emulation is the highest-risk area.** Frontend and library must remain useful without JIT/emulation.
- **JIT and signing:** iOS 26 + A15+ may need JIT launch scripts; StikDebug inside LiveContainer is recommended. LiveContainer guest apps are not fully isolated; extensions/remote push are unsupported.
- **No Home Screen replacement:** the app is a full-screen launcher experience; true widgets are in-app, not WidgetKit.
- **Licensing:** cores/emulators and any bundled libraries need license review before bundling. No copyrighted ROMs or unauthorized content; only owned/authorized games.
- **Build machine:** Linux can edit/check, but only macOS/Xcode can compile/sign; test on iPhone 15 inside LiveContainer + SideStore.
- **Source legality:** sources must support authorized content (homebrew, public domain, freely licensed, otherwise authorized). A URL alone is not a source; the adapter must know the site structure.