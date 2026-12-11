import Foundation
import Testing
@testable import ProjectRetro

@Suite("Save states")
struct SaveStateTests {
    @Test("Save state metadata and blobs round-trip through JSON storage")
    func saveStateRoundTrip() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("project-retro-save-states-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let store = JSONSaveStateStore(directory: directory)
        let gameID = UUID()
        let state = SaveState(gameID: gameID, emulatorCoreID: "delta", note: "Checkpoint")
        let payload = Data("save-state-payload".utf8)

        let saved = try store.write(state, data: payload)
        let loaded = try store.saveStates(for: gameID)
        #expect(loaded.count == 1)
        #expect(loaded.first?.id == state.id)
        #expect(loaded.first?.fileURL == saved.fileURL)
        #expect(try store.data(for: saved) == payload)

        try store.delete(saved)
        #expect(try store.saveStates(for: gameID).isEmpty)
    }
}