import Foundation

/// File storage backed by a managed directory in Application Support.
/// Originals are copied, not mutated; deletion only removes files inside the
/// managed root.
public final class ManagedFileStorage: FileStorage {
    private let root: URL

    public init() {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: "/tmp")
        root = base.appendingPathComponent("ProjectRetro/Managed", isDirectory: true)
        try? fm.createDirectory(at: root, withIntermediateDirectories: true)
    }

    public func copyIntoManagedStorage(_ url: URL) throws -> URL {
        let fm = FileManager.default
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }

        let fileExtension = url.pathExtension
        let destination = root.appendingPathComponent("\(UUID().uuidString).\(fileExtension)")
        try fm.copyItem(at: url, to: destination)
        return destination
    }

    public func makeBookmark(for url: URL) throws -> Data {
        try url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
    }

    public func resolve(_ bookmark: Data) throws -> URL {
        var isStale = false
        let url = try URL(resolvingBookmarkData: bookmark, options: [], relativeTo: nil, bookmarkDataIsStale: &isStale)
        _ = isStale
        return url
    }

    public func removeManagedFile(at url: URL) throws {
        let targetURL = url.standardizedFileURL
        guard isManaged(url) else {
            throw AppError.persistence("Refusing to remove a file outside managed storage.")
        }
        try FileManager.default.removeItem(at: targetURL)
    }

    public func isManaged(_ url: URL) -> Bool {
        let rootURL = root.standardizedFileURL
        let targetURL = url.standardizedFileURL
        return targetURL.path.hasPrefix(rootURL.path + "/")
    }
}