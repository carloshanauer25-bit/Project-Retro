import Foundation

/// Tiny JSON persistence helper. Atomic writes reduce the chance of a corrupt
/// file after a crash or force-quit.
public final class JSONFileStore<T: Codable> {
    public let fileName: String
    private let fileURL: URL

    public init(fileName: String, directory: URL? = nil) {
        self.fileName = fileName
        self.fileURL = (directory ?? JSONFileStore.defaultDirectory()).appendingPathComponent(fileName)
    }

    public static func defaultDirectory() -> URL {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: "/tmp")
        let directory = base.appendingPathComponent("ProjectRetro", isDirectory: true)
        try? fm.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    public func load() -> T? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    public func save(_ value: T) throws {
        let data = try JSONEncoder().encode(value)
        try data.write(to: fileURL, options: .atomic)
    }

    public func reset() throws {
        try? FileManager.default.removeItem(at: fileURL)
    }
}