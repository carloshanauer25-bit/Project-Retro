import Foundation

/// Stable identifier for the Emulator feature.
///
/// Views, navigation, and interaction design follow `design.md`. No emulation
/// runtime or core is implemented here; interfaces only.
public enum EmulatorFeature {
    public static let identifier = "emulator"
    public static let displayName = "Emulator"
}