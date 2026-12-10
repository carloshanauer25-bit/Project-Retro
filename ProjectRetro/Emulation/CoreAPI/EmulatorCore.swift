import Foundation

/// Registry/description entry for an emulator core or integrated backend.
/// Execution happens behind `EmulatorCoreRuntime` and adapter implementations.
public struct EmulatorCore: Identifiable, Codable, Hashable {
    public let id: String
    public var name: String
    public var version: String
    public var supportedSystems: [String]
    public var license: String
    public var capabilities: EmulatorCapabilities

    public init(
        id: String,
        name: String,
        version: String,
        supportedSystems: [String],
        license: String,
        capabilities: EmulatorCapabilities = EmulatorCapabilities()
    ) {
        self.id = id
        self.name = name
        self.version = version
        self.supportedSystems = supportedSystems
        self.license = license
        self.capabilities = capabilities
    }
}

public struct EmulatorCapabilities: Codable, Hashable, Sendable {
    public var supportsSaveStates: Bool
    public var supportsFastForward: Bool
    public var requiresJIT: Bool
    public var isEmbedded: Bool

    public init(
        supportsSaveStates: Bool = false,
        supportsFastForward: Bool = false,
        requiresJIT: Bool = false,
        isEmbedded: Bool = false
    ) {
        self.supportsSaveStates = supportsSaveStates
        self.supportsFastForward = supportsFastForward
        self.requiresJIT = requiresJIT
        self.isEmbedded = isEmbedded
    }
}