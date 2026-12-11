# Candidate emulator cores / backends

Documentation only. No core binaries, emulator apps, frameworks, or ROMs are vendored or downloaded.

The brief and chat name these candidates: **Delta, Manic Emu, MeloNX, PPSSPP, RetroArch, DolfiniOS, Provenance** (plus "other"). The published license is recorded below for attribution; exact system support, redistribution rights, and iOS 26/JIT behavior still need verification before integration. The earlier "DolfiNOS / Dreamcast" entry was wrong: the iOS GameCube/Wii project is DolphiniOS.

| Candidate | Published license | Likely role | Integration status | Notes / blockers |
|---|---|---|---|---|
| Delta | AGPL-3.0 | Mobile emulator for handheld/retro systems | Not added | Full-emulator app integration (adapter/launch), not necessarily a raw core. Original-code permission and App Store conditions must be honored; cores/dependencies retain their own licenses. |
| Manic Emu | AGPL-3.0; bundled cores/dependencies vary | All-in-one frontend with broad system coverage | Embedded target; no binary/core vendored | Open-source all-in-one iOS frontend with cores and dedicated emulators. Broader than Delta, including arcade and MS-DOS; no Switch in current supported list. Some platforms rely on external emulators. Embedding is a fork/merge or link-framework job, not an app-bundle embed; see `docs/EMBEDDED_MANIC.md`. Verify build/toolchain, redistribution, file UTI, and third-party terms. No ROMs/ISOs/BIOS included. |
| MeloNX | GPL-3.0 | Nintendo Switch emulator built on Ryujinx | Named Switch candidate; companion adapter stub | Open-source Switch emulator for iPhone/iPad, iPhone 11 or later per its site; Ryujinx-based code and dependencies have separate terms. `atariemulator://` is reported by third-party integration work as its URL scheme; verify on device. Legal/availability review still required; no firmware/keys/ROM included. |
| PPSSPP | GPL-2.0-or-later | PSP emulator | Not added | Full-emulator app; PSP may not require JIT for full speed on modern iPhones — verify. |
| RetroArch | GPL-3.0 frontend; cores vary | Multi-system frontend with libretro cores | Not added | Frontend and individual cores are separate decisions; each core has its own license/build. Some cores are non-commercial or restricted; do not assume all are usable. |
| DolfiniOS | GPL-2.0-or-later / GPLv3-compatible aggregate | GameCube/Wii emulator | Not added | Full-emulator app based on Dolphin. Corrects the old Dreamcast note. Verify iOS 26 compatibility, JIT, and redistribution. |
| Provenance | BSD-3-Clause app; bundled cores vary | Multi-system emulator | Not added | Full-emulator app; bundles 60+ cores under GPL/LGPL/MIT/BSD/etc. Check each core's own terms. |

Licenses are recorded from each project's published license terms. They are not legal clearance and do not grant a redistribution right.

Practical comparison: Delta is a focused iOS app for NES/SNES/N64/GB/GBC/GBA/DS and Genesis (beta). Manic Emu is broader, with Wii/GameCube/3DS/PSP/Saturn/Dreamcast/arcade/MS-DOS coverage, but its current supported list still does not include Switch. MeloNX is the Switch-specific Ryujinx-based path (GPLv3), with separate availability/legal/platform review. Manic Emu has an embedded target and a companion handoff adapter; the adapter is not embedding. MeloNX is a named Switch candidate with a companion adapter stub. Neither emulator is bundled or embedded here; all need build/toolchain and license/redistribution review. Switch still needs a separate runtime decision, with MeloNX as the named next candidate.

## System coverage matrix (data only, no binaries)

This matrix covers the systems the full product vision calls for. It is not a claim that every candidate has an iOS build, a JIT path, or a usable core for this app. Every entry is still “not bundled / not integrated.”

| System | Candidate emulator families | Notes |
|---|---|---|
| NES | Nestopia UE, Mesen, FCEUmm | Core/frontend candidates; no runtime bundled. |
| SNES | Snes9x, bsnes, Mesen-S | Core/frontend candidates; device/JIT checks. |
| Game Boy / Game Boy Color | SameBoy, Gambatte | Core/frontend candidates; compatibility checks. |
| Game Boy Advance | mGBA, VBA-M | Core/frontend candidates; save-state/input checks. |
| Nintendo DS | melonDS, DeSmuME, NooDS | Core/frontend candidates; enhancements/multiplayer checks. |
| Nintendo 64 | Mupen64Plus, simple64, parallel-n64 | Core/frontend candidates; accuracy/audio/JIT checks. |
| GameCube / Wii | Dolphin | Full-app/core candidates; Dolphin-based iOS builds need review. |
| Nintendo 3DS | Azahar | Full-app/core candidate; content handling needs review. |
| Nintendo Switch | Ryujinx, Sudachi, Yuzu | Legal/license/project-availability review required; no ROMs/keys. |
| PlayStation | DuckStation, Beetle PSX, SwanStation | Core/frontend candidates; disc/BIOS/legal handling checks. |
| PlayStation 2 | PCSX2 | Full-app/core candidate; desktop-first project needs iOS/toolchain verification. |
| PlayStation Portable | PPSSPP | Full-app candidate; JIT requirement needs verification. |
| Sega Master System / Game Gear | Genesis Plus GX, Kega Fusion | Core/frontend candidates; Kega Fusion terms need review. |
| Sega Genesis / Mega Drive | BlastEm, Genesis Plus GX, Picodrive | Core/frontend candidates; BIOS/license/accuracy checks. |
| Sega CD | Genesis Plus GX, Picodrive | Core/frontend candidates; CD/ROM handling checks. |
| Sega Saturn | Yabause, Mednafen | Full-app/core candidates; complex behavior/performance checks. |
| Sega Dreamcast | Flycast, Redream | Full-app/core candidates; Redream terms and NAND/legal handling need review. |
| MS-DOS / PC | DOSBox-X, DOSBox Staging, PCem | DOS environment required; not a bare ROM import. |
| Arcade | MAME, FinalBurn Neo, FBNeo | MAME is large/build/license sensitive; no ROMs or dumps. |

Optional extras are included because they are useful catalog data, not because they are built.

See `docs/PLAY_REQUIREMENTS.md` for the per-system checklist of what is still needed before a system can be played.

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