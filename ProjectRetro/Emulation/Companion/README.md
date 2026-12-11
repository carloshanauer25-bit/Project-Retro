# Companion-app handoff

`CompanionEmulatorAdapter` launches an installed Manic Emu or MeloNX app with a
user-owned game file. This is a handoff, not an embedded runtime: Project Retro
does not contain the emulator, a renderer, an input bridge, or a save-state
engine.

Current integration points:

- Manic Emu: broad systems, including arcade and MS-DOS; no Switch in its
  current supported list.
- MeloNX: Nintendo Switch only, Ryujinx-based, GPLv3.
- Both require JIT-capable hardware/toolchain behavior and device testing.

Unverified until a signed build runs on device:

- Whether the installed app accepts the file UTI and imports it without a
  manual step.
- Whether the app is installed/launchable on the target iOS version.
- URL schemes (`manicemu://`, `atariemulator://`) and app-group sharing, which
  third-party integration notes mention but this adapter does not rely on.
- Any legal/availability/redistribution restriction for the specific build.

No ROMs, firmware, keys, or BIOS files are bundled. The user must own/import the
game file.