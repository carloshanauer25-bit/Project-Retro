import Foundation

/// Local music library persistence. Implementations copy audio into
/// app-managed storage and keep playlists as ordered references.
public protocol MusicStore: AnyObject {
    func tracks() -> [Track]
    func playlists() -> [Playlist]
    func addTrack(from url: URL, displayName: String?) throws -> Track
    func removeTrack(id: UUID) throws
    func addPlaylist(_ playlist: Playlist) throws
    func removePlaylist(id: UUID) throws
    func addTrackToPlaylist(trackID: UUID, playlistID: UUID) throws
    func removeTrackFromPlaylist(trackID: UUID, playlistID: UUID) throws
}