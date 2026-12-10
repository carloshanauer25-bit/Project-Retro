# Emulation cores

This folder is reserved for core/emulator backend integration.

No core binaries, emulator apps, frameworks, or DLL-like objects are vendored here. Real cores are third-party C/C++ code with license, redistribution, toolchain, and JIT constraints that must be reviewed before bundling. Adding a core requires:

1. License/redistribution review and a note in `docs/LICENSING.md`.
2. A build that works on iOS 26 / arm64 (and the chosen JIT/non-JIT path).
3. An `EmulatorCore` registry entry and an `EmulatorCoreRuntime` adapter.
4. A `CoreManager` registration and capability/launch checks.

Do not download emulator cores or ROMs as part of scaffold work.