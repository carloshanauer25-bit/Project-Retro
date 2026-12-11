import Foundation

/// App-level build/configuration placeholders. Concrete values come from the
/// app target or `project.yml`, so signing and scheme differences stay external.
public enum AppConfigurationDefaults {
    public static let name = "Project Retro"
    public static let minimumiOSVersion = "26.0"
    public static let supportedDevice = "iPhone 15 (A16)"
}