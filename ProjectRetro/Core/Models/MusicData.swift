import Foundation

/// The persisted shape of the local music library. Tracks and playlists are
/// stored together so one save keeps their references consistent.
public struct MusicData: Codable, Sendable {
    public var tracks: [Track]
    public var playlists: [Playlist]

    public init(
        tracks: [Track] = [],
        playlists: [Playlist] = []
    ) {
        self.tracks = tracks
        self.playlists = playlists
    }
}