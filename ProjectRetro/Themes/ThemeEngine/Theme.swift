import Foundation

/// A declarative theme manifest reference.
///
/// Theme configuration is JSON, not hardcoded views. The manifest carries
/// colors, typography, icons, and assets; concrete values are intentionally
/// not baked into this scaffold and await the pending design skill.
public struct Theme: Identifiable, Codable, Hashable {
    public let id: String
    public var name: String
    public var version: String
    public var author: String
    public var isBuiltIn: Bool
    public var manifestURL: URL
    public var assetFolder: String?
    public var tokens: ThemeTokens?

    public init(
        id: String,
        name: String,
        version: String,
        author: String,
        isBuiltIn: Bool = false,
        manifestURL: URL,
        assetFolder: String? = nil,
        tokens: ThemeTokens? = nil
    ) {
        self.id = id
        self.name = name
        self.version = version
        self.author = author
        self.isBuiltIn = isBuiltIn
        self.manifestURL = manifestURL
        self.assetFolder = assetFolder
        self.tokens = tokens
    }
}