import Foundation

/// Discovery adapter boundary.
///
/// A source must know the site/service's structure; a bare URL is not enough.
/// Only authorized content (homebrew, public domain, freely licensed, or
/// otherwise authorized) is supported.
public protocol GameSource {
    var id: String { get }
    var name: String { get }
    var capabilities: SourceCapabilities { get }

    func search(query: String) async throws -> [SourceGame]
    func fetchDetails(id: String) async throws -> SourceGame
}