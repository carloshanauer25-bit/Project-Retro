import Foundation

/// Save-state metadata/blob storage boundary. Implementations manage the
/// app-container location; the emulator core produces/consumes the `Data`.
public protocol SaveStateStore {
    func saveStates(for gameID: UUID) throws -> [SaveState]
    @discardableResult
    func write(_ state: SaveState, data: Data) throws -> SaveState
    func data(for state: SaveState) throws -> Data
    func delete(_ state: SaveState) throws
}