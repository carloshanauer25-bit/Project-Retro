import Testing
@testable import ProjectRetro

@Suite("Library imports")
struct LibraryImportTests {
    @Test("Duplicate file checksums are rejected")
    func duplicateChecksumRejected() throws {
        let storage = ManagedFileStorage()
        let database = JSONFileDatabase()
        let logger = ConsoleLogger()
        let store = JSONLibraryStore(fileStorage: storage, database: database, logger: logger)

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("project-retro-\(UUID().uuidString).gba")
        try Data("not a real rom, just duplicate content".utf8).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        guard case .added = try store.importGame(from: url, displayName: nil) else {
            Issue.record("Expected the first import to be added")
            return
        }
        guard case .duplicate = try store.importGame(from: url, displayName: nil) else {
            Issue.record("Expected the second import to be a duplicate")
            return
        }
        #expect(store.games().count == 1)
    }
}