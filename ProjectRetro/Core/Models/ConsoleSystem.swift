import Foundation

/// A console/system definition supported by the library and emulator cores.
public struct ConsoleSystem: Identifiable, Codable, Hashable {
    public let id: String
    public var name: String
    public var supportedFormats: [String]
    public var coreCompatibility: [String]

    public init(
        id: String,
        name: String,
        supportedFormats: [String] = [],
        coreCompatibility: [String] = []
    ) {
        self.id = id
        self.name = name
        self.supportedFormats = supportedFormats
        self.coreCompatibility = coreCompatibility
    }
}