import Foundation

/// Composition root contract. The concrete container is created by the app
/// target once the Xcode project exists; this keeps SwiftUI out of the service
/// boundary and makes services replaceable.
public protocol DependencyContainer {
    var database: any Database { get }
    var fileStorage: any FileStorage { get }
    var networkClient: any NetworkClient { get }
    var logger: any RetroLogger { get }
}

/// Build/app configuration values. Concrete values come from the app target,
/// not from hardcoded source, so signing and scheme differences stay external.
public struct AppConfiguration: Sendable {
    public var appName: String
    public var bundleIdentifier: String
    public var minimumiOSVersion: String

    public init(
        appName: String = "Project Retro",
        bundleIdentifier: String = "com.example.projectretro",
        minimumiOSVersion: String = "26.0"
    ) {
        self.appName = appName
        self.bundleIdentifier = bundleIdentifier
        self.minimumiOSVersion = minimumiOSVersion
    }
}