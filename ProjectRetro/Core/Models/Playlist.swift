import Foundation

/// An ordered playlist. The music player is not implemented yet.
public struct Playlist: Identifiable, Codable, Hashable {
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