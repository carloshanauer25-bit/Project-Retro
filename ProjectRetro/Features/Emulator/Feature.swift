import Foundation

/// Stable identifier for the Emulator feature.
///
/// Views, navigation, and interaction design are intentionally not implemented:
/// frontend work is governed by the pending `skill.md`. No emulation runtime
/// or core is implemented here.
public enum EmulatorFeature {
    public static let identifier = "emulator"
    public static let displayName = "Emulator"
}