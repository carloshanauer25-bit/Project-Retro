import Foundation

/// A local music track reference. Music playback is not implemented yet.
public struct Track: Identifiable, Codable, Hashable {
    public let id: UUID
    public var fileURL: URL
    public var title: String
    public var artist: String?
    public var album: String?
    public var artworkURL: URL?
    public var durationMilliseconds: Int64?

    public init(
        id: UUID = UUID(),
        fileURL: URL,
        title: String,
        artist: String? = nil,
        album: String? = nil,
        artworkURL: URL? = nil,
        durationMilliseconds: Int64? = nil
    ) {
        self.id = id
        self.fileURL = fileURL
        self.title = title
        self.artist = artist
        self.album = album
        self.artworkURL = artworkURL
        self.durationMilliseconds = durationMilliseconds
    }
}