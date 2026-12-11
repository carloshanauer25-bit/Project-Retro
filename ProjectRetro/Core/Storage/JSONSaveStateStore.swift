import Foundation

/// JSON-backed save-state metadata and blob storage. The emulator core writes
/// the blob; this store keeps the index and enforces one blob per state.
public final class JSONSaveStateStore: SaveStateStore, @unchecked Sendable {
    private let metadataStore: JSONFileStore<[SaveState]>
    private let storageDirectory: URL

    public init(
        fileName: String = "save_states.json",
        directory: URL? = nil
    ) {
        let base = directory ?? JSONFileStore.defaultDirectory().appendingPathComponent("SaveStates", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        self.storageDirectory = base
        self.metadataStore = JSONFileStore(fileName: fileName, directory: base)
    }

    public func saveStates(for gameID: UUID) throws -> [SaveState] {
        let states = try metadataStore.load() ?? []
        return states
            .filter { $0.gameID == gameID }
            .sorted { $0.createdAt > $1.createdAt }
    }

    @discardableResult
    public func write(_ state: SaveState, data: Data) throws -> SaveState {
        let destination = state.fileURL ?? storageDirectory.appendingPathComponent("\(state.id.uuidString).sav")
        try data.write(to: destination, options: .atomic)

        var updated = state
        updated.fileURL = destination
        updated.fileSizeBytes = Int64(data.count)

        var states = try metadataStore.load() ?? []
        if let index = states.firstIndex(where: { $0.id == state.id }) {
            states[index] = updated
        } else {
            states.append(updated)
        }
        try metadataStore.save(states)
        return updated
    }

    public func data(for state: SaveState) throws -> Data {
        let url = state.fileURL ?? storageDirectory.appendingPathComponent("\(state.id.uuidString).sav")
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw AppError.notFound
        }
        return try Data(contentsOf: url)
    }

    public func delete(_ state: SaveState) throws {
        let url = state.fileURL ?? storageDirectory.appendingPathComponent("\(state.id.uuidString).sav")
        try? FileManager.default.removeItem(at: url)

        var states = try metadataStore.load() ?? []
        guard let index = states.firstIndex(where: { $0.id == state.id }) else {
            throw AppError.notFound
        }
        states.remove(at: index)
        try metadataStore.save(states)
    }
}