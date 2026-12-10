# Project Retro — Next steps

**Where things stand:** UI-free scaffold in `/opt/data/workspace/Project-Retro` (branch `main`,
no remote). 36 Swift files = 14 models + 7 protocols; verify script passes; no Xcode project,
UI, binaries, cores, or ROMs. No Swift toolchain here, so validation is structural only.
Full detail: `PROJECT_STATUS.md`.

## Do next, in this order

1. **Get the missing inputs (blocking).** `skill.md` from the ChatGPT data-export zip; decisions
   1–7 from `docs/tasks.md` (play behavior, ROM storage, emulator priorities, essential features,
   JIT-dependent apps, visual style, ambition); approved/licensed core or emulator candidates;
   GitHub remote (this environment has no `gh`/auth). Nothing UI-related can start without `skill.md`.
2. **Build Prototype 0.1 vertical slice first — before any other feature.** Open app → 3DS-inspired
   home → import a game file → artwork in library → details → switch home layout → force-quit and
   relaunch with everything intact. It must work with no emulator running. Minimum scope: app shell
   and navigation, dependency container, local persistence for models/settings/layout, document-picker
   import with bookmarks/managed copy and SHA-256 duplicate detection, library list/details with
   artwork, two layout presets with persisted selection, and a persistence test.
3. **Then Phase 1 — foundation/app shell/navigation/database/models/settings.** Finish the container,
   persistence/migrations, logging/error handling, settings storage. Completion test: close/reopen,
   settings, collections, and library data intact.
4. **Then Phase 2 — library/file manager.** Format detection, manual additions, collections, favorites,
   sorting/filtering/search, managed storage, storage management.
5. **Then Phase 3 — home/themes.** Layout engine, first 3DS layout, grid/folders/dock/pages, widgets,
   declarative theme JSON, Wii and PSP/XMB presets, saved user layouts.
6. **Phase 4 — discover/sources.** Real `GameSource`/`DownloadableGameSource` implementations, built-in
   and custom JSON sources, validation, unified search, download manager with retry/checksum/extraction.
7. **Phase 5 — emulation, one core only, last of the big risks.** Only after decisions 3/5 and license
   review. Real-device test inside LiveContainer + SideStore on iPhone 15; non-JIT fallback; launch
   orchestration (direct → document handoff → manual).
8. **Phases 6–8** — additional systems/features, music/advanced widgets, polish and 1.0 release prep.

## Decisions needed from the user

- Play button: automatic with fallback / always ask / always preferred.
- ROM storage: keep originals / centralized library / both.
- Emulator priorities: Delta, PPSSPP, RetroArch, DolfiniOS, Provenance, other.
- Essential features: per-game selection, auto-detection, playtime, RetroAchievements, save states,
  controller profiles, cloud sync.
- Which JIT-dependent apps the user runs (UTM, Dolphin, PlayStation/Nintendo emulators, other).
- Visual style: Apple-like minimal / cyberpunk / Nothing OS / Linux rice-terminal / custom experimental.
- Ambition: useful / technically impressive / original / combination.
- Whether to create/push the GitHub repo and who owns it.

## Do not do yet

- Do not design or implement UI/screens/layouts/themes/icons without `skill.md`.
- Do not add emulator binaries, cores, ROMs, or copyrighted content.
- Do not create an Xcode project, `.ipa`, signing assets, or push to GitHub.
- Do not modify Swift code, models, protocols, or repo structure without asking.

## Useful commands

```bash
cd /opt/data/workspace/Project-Retro
python3 Scripts/verify_scaffold.py   # structural check; passes today
git status --short
```

Note: the verifier does not check brace balance; it was verified separately.
