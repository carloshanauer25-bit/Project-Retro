import Foundation

/// One imported or original game file (a disc, revision, or extracted member).
///
/// The repository/service owns the relationship between a `Game` and its
/// `GameFile` entries. Imports are copied into app-managed storage; original
/// files are left untouched.
public struct GameFile: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var gameID: UUID
    public var displayName: String
    public var url: URL
    public var bookmarkData: Data?
    public var format: String
    public var sizeBytes: Int64
    public var checksum: String?
    public var isManagedCopy: Bool
    public var importedAt: Date

    public init(
        id: UUID = UUID(),
        gameID: UUID,
        displayName: String,
        url: URL,
        bookmarkData: Data? = nil,
        format: String,
        sizeBytes: Int64,
        checksum: String? = nil,
        isManagedCopy: Bool = false,
        importedAt: Date = Date()
    ) {
        self.id = id
        self.gameID = gameID
        self.displayName = displayName
        self.url = url
        self.bookmarkData = bookmarkData
        self.format = format
        self.sizeBytes = sizeBytes
        self.checksum = checksum
        self.isManagedCopy = isManagedCopy
        self.importedAt = importedAt
    }
}