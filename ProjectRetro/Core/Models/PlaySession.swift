import Foundation

/// A play session and the playtime attributed to it.
public struct PlaySession: Identifiable, Codable, Hashable {
    public let id: UUID
    public var gameID: UUID
    public var startedAt: Date
    public var endedAt: Date?
    public var durationMilliseconds: Int64
    public var emulatorCoreID: String?

    public init(
        id: UUID = UUID(),
        gameID: UUID,
        startedAt: Date,
        endedAt: Date? = nil,
        durationMilliseconds: Int64 = 0,
        emulatorCoreID: String? = nil
    ) {
        self.id = id
        self.gameID = gameID
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.durationMilliseconds = durationMilliseconds
        self.emulatorCoreID = emulatorCoreID
    }
}