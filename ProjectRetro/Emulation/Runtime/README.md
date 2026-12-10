# Emulation runtime

This folder is reserved for runtime plumbing once a core is integrated: session lifecycle, frame/audio/input bridge, performance measurement, and non-JIT fallback behavior.

Nothing is implemented here yet. `EmulatorCoreRuntime`, `EmulatorAdapter`, `CoreManager`, and `SaveStateStore` are interfaces only; no emulation runtime, renderer, or core is faked.