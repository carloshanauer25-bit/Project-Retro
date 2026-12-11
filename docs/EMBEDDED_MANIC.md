# Embedded Manic Emu — target and blocked state

Status: **target selected; implementation not started.** No Manic Emu binary,
core, framework, or ROM is vendored in this repository. This document is the
acceptance gate for embedding, not evidence that embedding works.

## What “embed” can mean on iOS

1. **Fork/merge Manic source** into Project Retro (or a Swift package target).
   This is the realistic path if Manic exposes a reusable engine/framework.
   The result is a combined work under Manic’s AGPL-3.0 terms; Project Retro
   and the combined build need source/license/relinking review.
2. **Link a Manic-built framework/library** if one exports a usable public API
   and can run offscreen/headless. Check the module map, headers, entitlements,
   JIT behavior, and whether the renderer/input bridge is usable from another
   app.
3. **Bundle Manic’s `.app` and launch it** is not embedding. That is the
   companion handoff already implemented: Project Retro opens a user file in
   the installed app. iOS cannot host another app’s UI inside your app.
4. **App extension/embedded framework** only works if Manic actually ships
   one. An arbitrary app bundle is not embeddable.

Do not call it “embedded Manic” until option 1 or 2 has been built and tested.

## Current state

- `CoreCatalog.manicemu` is a candidate; `isBundled: false`.
- `CompanionEmulatorAdapter` only opens a file URL with the installed Manic app.
  It has no embedded runtime.
- `CoreRegistryManager.makeRuntime(for:)` still throws `emulatorUnavailable`.
- The repo contains no Manic binary, core, framework, or ROM. It is currently
  about 3.5 MB of source/docs/tests.
- This container has no Swift/Xcode toolchain, so no build, sign, or device run
  is possible here.

## Artifacts needed before embedding

- Manic source commit/tag and build instructions; exact Xcode/iOS SDK/toolchain.
- Exported framework/library or module map, public headers, and a clear answer
  to “can the engine run without its app UI?”
- Core/static libraries for each target system, with version, license, build
  flags, entitlements, and per-system inventory. Manic’s current list includes
  NES/SNES/GB/GBC/GBA/NDS/N64/GC/Wii/3DS/PS1/PS2/PSP/Master System/Game Gear/
  Genesis/Sega CD/Saturn/Dreamcast/arcade/MS-DOS; it does not include Switch.
- Renderer, audio, input, save-state, and JIT/non-JIT path details.
- Signing/entitlements and the distribution decision (App Store vs side-load).
- A binary inventory with SHA-256, size, source URL, license, and build date.
  No untracked or unexplained binaries.

## Architecture changes when artifacts exist

- Add an `EmbeddedManicRuntime` (or wrapper) implementing
  `EmulatorCoreRuntime`: initialize, load, run frame, reset, stop, save/load
  state.
- Register `manicemu` in `CoreManager` as embedded, with capabilities for JIT,
  video, audio, input, and save states.
- Change the Emulator tab to use the embedded runtime when available; keep the
  companion adapter as a fallback only if the user chooses it.
- Surface missing binaries/cores/render/input as explicit errors; do not fall
  back silently to “it works.”
- Add tests for registration, supported systems, initialize/load/run/stop,
  missing-artifact failure, and save/load round-trip if supported.

## License and distribution gate

- Manic Emu is AGPL-3.0. If Project Retro is a combined work with Manic, AGPL
  source/relinking/copyleft obligations may apply; this is not a permissive
  integration. Bundled cores/dependencies have separate licenses.
- Manic’s own freemium/App Store conditions and Apple’s rules still apply.
  “Open source” does not automatically clear redistribution or App Store use.
- No firmware/keys/ROMs. The user owns/imports the game file.
- Get license/legal review before adding any binary or core.

## Acceptance test

Build on a Mac with Xcode, install on an iPhone 15/LiveContainer, launch the
embedded Manic runtime, open a user-owned file, verify video/audio/input,
save/restore, and performance. Add license notices and confirm no missing
binary/core at runtime. If embedding is infeasible, fall back to the documented
companion handoff or another candidate and record why.