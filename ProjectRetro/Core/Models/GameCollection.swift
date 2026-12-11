import Foundation

/// A named collection of games. Smart/rule-based collections are intentionally
/// not modeled yet; the brief's v1 shape is a manual ordered list.
public struct GameCollection: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var sortOrder: Int
    public var gameIDs: [UUID]

    public init(
        id: UUID = UUID(),
        name: String,
        sortOrder: Int = 0,
        gameIDs: [UUID] = []
    ) {
        self.id = id
        self.name = name
        self.sortOrder = sortOrder
        self.gameIDs = gameIDs
    }
}