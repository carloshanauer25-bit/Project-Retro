import Foundation

/// File storage boundary: document picker input, security-scoped bookmarks,
/// app-managed copies, and deletion.
///
/// Original files are never mutated unless the user explicitly chooses to
/// manage them.
public protocol FileStorage {
    /// Copies a user-selected file into app-managed storage.
    func copyIntoManagedStorage(_ url: URL) throws -> URL

    /// Creates a security-scoped bookmark for a file outside app storage.
    func makeBookmark(for url: URL) throws -> Data

    /// Resolves a security-scoped bookmark to a file URL.
    func resolve(_ bookmark: Data) throws -> URL

    /// Removes a managed file. Does not touch original sources unless managed.
    func removeManagedFile(at url: URL) throws

    /// True when the URL is inside the app-managed root.
    func isManaged(_ url: URL) -> Bool
}