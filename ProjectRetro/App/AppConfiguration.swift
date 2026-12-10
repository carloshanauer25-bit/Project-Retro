import Foundation

/// App-level build/configuration placeholders.
///
/// There is intentionally no SwiftUI app entry point in this scaffold:
/// the app target is created on macOS/Xcode, and UI design is governed by the
/// pending `skill.md`.
public enum AppConfigurationDefaults {
    public static let name = "Project Retro"
    public static let minimumiOSVersion = "26.0"
    public static let supportedDevice = "iPhone 15 (A16)"
}