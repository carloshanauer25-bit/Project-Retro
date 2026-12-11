import Foundation

/// The persisted shape of the library. Games and their files are stored
/// together so one save keeps IDs, relationships, and collections consistent.
public struct LibraryData: Codable, Sendable {
    public var games: [Game]
    public var files: [GameFile]
    public var collections: [GameCollection]

    public init(
        games: [Game] = [],
        files: [GameFile] = [],
        collections: [GameCollection] = []
    ) {
        self.games = games
        self.files = files
        self.collections = collections
    }
}