import Foundation

/// Metadata for a save state. The save-state blob itself is stored separately
/// through `SaveStateStore` and may be tied to an emulator core version.
public struct SaveState: Identifiable, Codable, Hashable {
    public let id: UUID
    public var gameID: UUID
    public var emulatorCoreID: String
    public var createdAt: Date
    public var fileURL: URL?
    public var fileSizeBytes: Int64?
    public var isAutosave: Bool
    public var note: String?

    public init(
        id: UUID = UUID(),
        gameID: UUID,
        emulatorCoreID: String,
        createdAt: Date = Date(),
        fileURL: URL? = nil,
        fileSizeBytes: Int64? = nil,
        isAutosave: Bool = false,
        note: String? = nil
    ) {
        self.id = id
        self.gameID = gameID
        self.emulatorCoreID = emulatorCoreID
        self.createdAt = createdAt
        self.fileURL = fileURL
        self.fileSizeBytes = fileSizeBytes
        self.isAutosave = isAutosave
        self.note = note
    }
}