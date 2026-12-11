import Foundation

/// A game as returned by a source. Source claims are unverified until checked.
public struct SourceGame: Identifiable, Hashable, Sendable {
    public let id: String
    public var title: String
    public var systemID: String?
    public var artworkURL: URL?
    public var summary: String?
    public var sourceID: String
    public var checksum: String?
    public var license: String?
    public var downloadURL: URL?

    public init(
        id: String,
        title: String,
        systemID: String? = nil,
        artworkURL: URL? = nil,
        summary: String? = nil,
        sourceID: String,
        checksum: String? = nil,
        license: String? = nil,
        downloadURL: URL? = nil
    ) {
        self.id = id
        self.title = title
        self.systemID = systemID
        self.artworkURL = artworkURL
        self.summary = summary
        self.sourceID = sourceID
        self.checksum = checksum
        self.license = license
        self.downloadURL = downloadURL
    }
}