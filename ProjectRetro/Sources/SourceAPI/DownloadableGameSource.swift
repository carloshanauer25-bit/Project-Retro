import Foundation

/// Adds authorized download resolution to a `GameSource`.
public protocol DownloadableGameSource: GameSource {
    func downloadURL(for game: SourceGame) async throws -> URL
}