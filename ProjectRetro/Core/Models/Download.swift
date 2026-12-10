import Foundation

/// A download job. Downloaded is not playable until extraction/validation.
public struct Download: Identifiable, Codable, Hashable {
    public let id: UUID
    public var sourceID: String
    public var sourceGameID: String
    public var gameID: UUID?
    public var destinationURL: URL?
    public var progress: Double
    public var status: DownloadStatus
    public var retryCount: Int
    public var expectedChecksum: String?

    public init(
        id: UUID = UUID(),
        sourceID: String,
        sourceGameID: String,
        gameID: UUID? = nil,
        destinationURL: URL? = nil,
        progress: Double = 0,
        status: DownloadStatus = .queued,
        retryCount: Int = 0,
        expectedChecksum: String? = nil
    ) {
        self.id = id
        self.sourceID = sourceID
        self.sourceGameID = sourceGameID
        self.gameID = gameID
        self.destinationURL = destinationURL
        self.progress = progress
        self.status = status
        self.retryCount = retryCount
        self.expectedChecksum = expectedChecksum
    }

    public var isTerminal: Bool {
        switch status {
        case .completed, .failed, .cancelled:
            return true
        case .queued, .downloading, .paused, .verifying, .extracting:
            return false
        }
    }
}

public enum DownloadStatus: String, Codable, CaseIterable, Sendable {
    case queued
    case downloading
    case paused
    case verifying
    case extracting
    case completed
    case failed
    case cancelled
}