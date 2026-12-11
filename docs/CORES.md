# Candidate emulator cores / backends

Documentation only. No core binaries, emulator apps, frameworks, or ROMs are vendored or downloaded.

The brief and chat name these candidates: **Delta, PPSSPP, RetroArch, DolfiniOS, Provenance** (plus "other"). The published license is recorded below for attribution; exact system support, redistribution rights, and iOS 26/JIT behavior still need verification before integration. The earlier "DolfiNOS / Dreamcast" entry was wrong: the iOS GameCube/Wii project is DolphiniOS.

| Candidate | Published license | Likely role | Integration status | Notes / blockers |
|---|---|---|---|---|
| Delta | AGPL-3.0 | Mobile emulator for handheld/retro systems | Not added | Full-emulator app integration (adapter/launch), not necessarily a raw core. Original-code permission and App Store conditions must be honored; cores/dependencies retain their own licenses. |
| PPSSPP | GPL-2.0-or-later | PSP emulator | Not added | Full-emulator app; PSP may not require JIT for full speed on modern iPhones — verify. |
| RetroArch | GPL-3.0 frontend; cores vary | Multi-system frontend with libretro cores | Not added | Frontend and individual cores are separate decisions; each core has its own license/build. Some cores are non-commercial or restricted; do not assume all are usable. |
| DolfiniOS | GPL-2.0-or-later / GPLv3-compatible aggregate | GameCube/Wii emulator | Not added | Full-emulator app based on Dolphin. Corrects the old Dreamcast note. Verify iOS 26 compatibility, JIT, and redistribution. |
| Provenance | BSD-3-Clause app; bundled cores vary | Multi-system emulator | Not added | Full-emulator app; bundles 60+ cores under GPL/LGPL/MIT/BSD/etc. Check each core's own terms. |

Licenses are recorded from each project's published license terms. They are not legal clearance and do not grant a redistribution right.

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