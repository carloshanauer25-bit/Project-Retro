import Foundation

/// An ordered playlist. `MusicPlayer` plays a track list, and the music
/// store persists playlist membership; no external service integration is
/// included in 0.1.
public struct Playlist: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var trackIDs: [UUID]
    public var sortOrder: Int

    public init(
        id: UUID = UUID(),
        name: String,
        trackIDs: [UUID] = [],
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.trackIDs = trackIDs
        self.sortOrder = sortOrder
    }
}