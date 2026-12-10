# Candidate emulator cores / backends

Documentation only. No core binaries, emulator apps, frameworks, or ROMs are vendored or downloaded.

The brief and chat name these candidates: **Delta, PPSSPP, RetroArch, DolfiniOS, Provenance** (plus "other"). Exact system support, license, redistribution rights, and iOS 26/JIT behavior must be verified per candidate before integration.

| Candidate | Likely role | Integration status | Notes / blockers |
|---|---|---|---|
| Delta | Mobile emulator for handheld/retro systems | Not added | Full-emulator app integration (adapter/launch), not necessarily a raw core. License/redistribution and JIT path must be checked. |
| PPSSPP | PSP emulator | Not added | Full-emulator app; transcript notes PSP may not require JIT for full speed on modern iPhones — verify. |
| RetroArch | Multi-system frontend with libretro cores | Not added | Frontend vs. individual libretro cores are separate decisions; each core has its own license/build. |
| DolfiniOS | Dreamcast emulator | Not added | Full-emulator app; verify iOS 26 compatibility, JIT, and redistribution. |
| Provenance | Multi-system emulator | Not added | Full-emulator app; verify system support, license, and integration mode. |

## Architecture distinction

- **Embedded core** (e.g. a libretro core): needs an `EmulatorCoreRuntime` implementation, video/audio/input bridge, save-state support, and JIT/non-JIT handling. Highest integration effort.
- **Full emulator app**: needs an `EmulatorAdapter` (URL scheme, document handoff, share extension, manual launch) plus per-game configuration passthrough only for supported settings. Lower runtime work, but the emulator must be installed/available and the launch path verified.

Either way, the app must warn when an emulator/core is unavailable or incapable, and must fall back gracefully (direct launch → document handoff → manual launch where applicable).

## Required before any core is added

1. License/redistribution review and a `docs/LICENSING.md` note.
2. iOS 26 / arm64 build and device test (iPhone 15) in LiveContainer + SideStore.
3. JIT requirement confirmed; non-JIT fallback identified.
4. `EmulatorCore` registry entry and runtime/adapter implementation.
5. `CoreManager` registration and capability/launch checks.

User decision needed: which candidates to prioritize (see `docs/tasks.md`, open decision #3).