import Foundation

/// A configured discovery source.
public struct Source: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public var name: String
    public var url: URL?
    public var type: SourceType
    public var isEnabled: Bool

    public init(
        id: String,
        name: String,
        url: URL? = nil,
        type: SourceType,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.name = name
        self.url = url
        self.type = type
        self.isEnabled = isEnabled
    }
}

public enum SourceType: String, Codable, CaseIterable, Sendable {
    case jsonCatalog
    case restApi
    case rssAtom
    case romm
    case homebrewRepo
    case customPlugin
}