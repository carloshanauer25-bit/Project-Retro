import Foundation

/// How an emulator/core can be launched. Never assume a URL scheme grants file
/// access; iOS sandboxing may require document handoff instead.
public enum LaunchMethod: String, Codable, CaseIterable, Sendable {
    case directURLScheme
    case documentHandoff
    case shareExtension
    case manualLaunch
}

public struct EmulatorLaunchCapabilities: Codable, Hashable, Sendable {
    public var canDetectInstalled: Bool
    public var supportsDirectLaunch: Bool
    public var supportsDocumentHandoff: Bool
    public var supportsShareExtension: Bool
    public var supportsManualLaunch: Bool
    public var requiresJIT: Bool

    public init(
        canDetectInstalled: Bool = false,
        supportsDirectLaunch: Bool = false,
        supportsDocumentHandoff: Bool = false,
        supportsShareExtension: Bool = false,
        supportsManualLaunch: Bool = false,
        requiresJIT: Bool = false
    ) {
        self.canDetectInstalled = canDetectInstalled
        self.supportsDirectLaunch = supportsDirectLaunch
        self.supportsDocumentHandoff = supportsDocumentHandoff
        self.supportsShareExtension = supportsShareExtension
        self.supportsManualLaunch = supportsManualLaunch
        self.requiresJIT = requiresJIT
    }
}

public enum LaunchResult: Sendable {
    case launched(LaunchMethod)
    case requiresManualLaunch
}

/// A game file targeted for emulation, decoupled from the domain `Game` so the
/// emulation layer does not depend on feature/domain types.
public struct EmulationTarget: Sendable {
    public let gameID: UUID
    public let fileURL: URL
    public let systemID: String

    public init(gameID: UUID, fileURL: URL, systemID: String) {
        self.gameID = gameID
        self.fileURL = fileURL
        self.systemID = systemID
    }
}

/// Per-emulator launch capabilities and orchestration. Implementations encode
/// URL schemes, document handoff, share extensions, and manual launch.
public protocol EmulatorAdapter: Sendable {
    var identifier: String { get }
    var supportedSystems: [String] { get }

    func detectAvailability() async -> Bool
    func capabilities() async -> EmulatorLaunchCapabilities
    func launch(_ target: EmulationTarget) async throws -> LaunchResult
}