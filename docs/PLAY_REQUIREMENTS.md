# What is still needed to play

This is the gap between the current 0.1 prototype and a system that can actually be played. It is a planning checklist, not a legal opinion or a claim that any emulator, core, firmware, key, or ROM is bundled.

## Common requirements for every system

1. Emulator binary or runtime built for iOS arm64, or a verified host/document-launch path.
2. License/redistribution review plus required notices and attribution.
3. Video, audio, and input bridges; frame pacing; pause/resume/reset/stop.
4. Launch orchestration and per-game configuration passthrough for supported settings.
5. Save files and save-state capture/restore.
6. User-owned ROM/disc/CIA/XCI/etc. files; no firmware, keys, or ROMs are bundled.
7. iOS build, device, and JIT/non-JIT performance/battery checks.
8. One working console end-to-end before adding more systems.

## Per-system gaps

| System | Candidate emulator | What is still needed |
|---|---|---|
| NES | Nestopia UE, Mesen, or FCEUmm | Runtime/build/integration, video/audio/input, launch/config, save states, tested game file. No ROM. |
| SNES | Snes9x, bsnes, or Mesen-S | Runtime/build/integration, accuracy/audio, launch/config, save states, device/JIT checks. No ROM. |
| Game Boy / Game Boy Color | SameBoy or Gambatte | Runtime/build/integration, launch/config, save states, compatibility checks. No ROM. |
| Game Boy Advance | mGBA or VBA-M | Runtime/build/integration, launch/config, save states, input/compatibility checks. No ROM. |
| Nintendo DS | melonDS, DeSmuME, or NooDS | Runtime/build/integration, enhancements/multiplayer, launch/config, save states, BIOS handling where required. No BIOS/firmware/ROM. |
| Nintendo 64 | Mupen64Plus, simple64, or parallel-n64 | Runtime/build/integration, accuracy/audio/JIT, launch/config, save states, performance checks. No ROM. |
| GameCube / Wii | Dolphin / DolphiniOS | iOS/JIT-capable build/integration, launch/config, save states, BIOS/Wii NAND handling where required. No BIOS/firmware/ROM. |
| Nintendo 3DS | Azahar | Runtime/build/integration, CIA/eShop/content handling, launch/config, save states, firmware/keys handling if required. No firmware/keys/ROM. |
| Nintendo Switch | MeloNX (Ryujinx-based, GPLv3), Ryujinx, Sudachi, or Yuzu | Source/build/license and project-availability review, iOS arm64 build and JIT/non-JIT test, launch/config, save states, per-game setup. No firmware/keys/ROM. Legal/distribution review is still required before shipping. |
| PlayStation | DuckStation, Beetle PSX, or SwanStation | Runtime/build/integration, disc/BIOS/legal handling, launch/config, save states, performance checks. No BIOS/firmware/ROM. |
| PlayStation 2 | PCSX2 | Runtime/build/integration, desktop-first project iOS/toolchain verification, launch/config, save states, BIOS/disc handling where required. No BIOS/firmware/ROM. |
| PlayStation Portable | PPSSPP | Runtime/build/integration, JIT/non-JIT verification, launch/config, save states, firmware handling where required. No firmware/ROM. |
| Sega Master System / Game Gear | Genesis Plus GX or Kega Fusion | Runtime/build/integration, launch/config, save states, license/use-term review for any non-free candidate. No ROM. |
| Sega Genesis / Mega Drive | BlastEm, Genesis Plus GX, or Picodrive | Runtime/build/integration, BIOS/license handling, launch/config, save states, accuracy checks. No BIOS/firmware/ROM. |
| Sega CD | Genesis Plus GX or Picodrive | Runtime/build/integration, CD/ROM handling, launch/config, save states, BIOS/license checks. No BIOS/firmware/ROM. |
| Sega Saturn | Yabause or Mednafen | Runtime/build/integration, complex behavior/performance, launch/config, save states, BIOS/disc handling where required. No BIOS/firmware/ROM. |
| Sega Dreamcast | Flycast or Redream | Runtime/build/integration, NAND/legal handling, launch/config, save states, license/use-term review for any non-free candidate. No BIOS/firmware/NAND/ROM. |
| MS-DOS / PC | DOSBox-X, DOSBox Staging, or PCem | Runtime/build/integration, DOS environment/configuration, launch/config, save states, machine/device compatibility checks. No game files. |
| Arcade | MAME, FinalBurn Neo, or FBNeo | Runtime/build/integration, large MAME build/license review, launch/config, save states, user-owned ROM/dump files. No ROM dumps/game files. |

## Notes

- Bundling emulator code is not the same as bundling ROMs, firmware, or keys. Emulator licenses and distribution rules still need review, especially for Switch and other newer projects.
- “Legal in principle” does not mean “cleared for this app, this version, this platform, and this jurisdiction.” The specific build, license, and shipping terms must be checked.
- Manic Emu is an all-in-one app. The current implementation is a companion handoff: hand the user-owned file to Manic Emu for import/launch. The user now targets embedded Manic, which is a separate build/fork or link-framework job and requires the gates in `docs/EMBEDDED_MANIC.md`; an app bundle is not embedded into another app. Third-party notes mention `manicemu://<gameId>` and app group `group.aoshuang.manicemu`; treat those as unverified until tested against a signed build.
- The first playable milestone should be one console with a legally obtained game, a verified runtime/launch path, save/restore, and device testing. Multi-system can come after that.