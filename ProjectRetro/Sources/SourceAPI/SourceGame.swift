import Foundation

/// A game as returned by a source. Source claims are unverified until checked.
public struct SourceGame: Identifiable, Hashable, Sendable {
    public let id: String
    public var title: String
    public var systemID: String?
    public var artworkURL: URL?
    public var summary: String?
    public var sourceID: String

    public init(
        id: String,
        title: String,
        systemID: String? = nil,
        artworkURL: URL? = nil,
        summary: String? = nil,
        sourceID: String
    ) {
        self.id = id
        self.title = title
        self.systemID = systemID
        self.artworkURL = artworkURL
        self.summary = summary
        self.sourceID = sourceID
    }
}