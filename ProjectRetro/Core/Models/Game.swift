import Foundation

/// A game title in the Project Retro library.
///
/// Game identity is separate from game files: one game can have multiple files,
/// versions, discs, or regions, and can exist before any file is imported.
public struct Game: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var title: String
    public var systemID: String
    public var artworkURL: URL?
    /// Case art that ships with the game or is attached by the user.
    public var caseArtworkURL: URL?
    public var preferredEmulatorCoreID: String?
    public var summary: String?
    public var region: String?
    public var isFavorite: Bool
    public var playtimeMilliseconds: Int64
    public var lastPlayedAt: Date?
    public var fileIDs: [UUID]
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        systemID: String,
        artworkURL: URL? = nil,
        caseArtworkURL: URL? = nil,
        preferredEmulatorCoreID: String? = nil,
        summary: String? = nil,
        region: String? = nil,
        isFavorite: Bool = false,
        playtimeMilliseconds: Int64 = 0,
        lastPlayedAt: Date? = nil,
        fileIDs: [UUID] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.systemID = systemID
        self.artworkURL = artworkURL
        self.caseArtworkURL = caseArtworkURL
        self.preferredEmulatorCoreID = preferredEmulatorCoreID
        self.summary = summary
        self.region = region
        self.isFavorite = isFavorite
        self.playtimeMilliseconds = playtimeMilliseconds
        self.lastPlayedAt = lastPlayedAt
        self.fileIDs = fileIDs
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}