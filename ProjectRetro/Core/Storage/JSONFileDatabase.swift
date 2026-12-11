import Foundation

/// JSON-backed database surface. The prototype keeps one Application Support
/// directory for all app state; a future SwiftData or SQLite implementation
/// can replace this without changing the stores' contracts.
public final class JSONFileDatabase: Database {
    public let directory: URL

    public init() {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: "/tmp")
        directory = base.appendingPathComponent("ProjectRetro", isDirectory: true)
        try? fm.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    public var isAvailable: Bool {
        FileManager.default.fileExists(atPath: directory.path)
    }

    public func flush() throws {
        // JSON writes are atomic; no extra flush is required for the slice.
    }

    public func reset() throws {
        try FileManager.default.removeItem(at: directory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
}