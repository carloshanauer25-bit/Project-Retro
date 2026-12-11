import Foundation

/// Coordinates enabled sources and fans out searches. Implementations must not
/// duplicate scraping/networking inside widgets or features.
public protocol SourceManager: Sendable {
    var sources: [Source] { get }
    func updateSources(_ sources: [Source])
    func source(for identifier: String) -> any GameSource
    func search(query: String) async throws -> [SourceGame]
    func refresh(_ source: Source) async throws
}