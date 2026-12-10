import Foundation

/// Errors surfaced across Project Retro's service boundaries.
public enum AppError: Error, LocalizedError, Sendable {
    case notFound
    case alreadyExists
    case invalidFile(String)
    case unreadableFile(String)
    case checksumMismatch(expected: String, actual: String)
    case network(String)
    case sourceUnavailable(String)
    case downloadFailed(String)
    case emulatorUnavailable(String)
    case emulatorLaunchFailed(String)
    case persistence(String)

    public var errorDescription: String? {
        switch self {
        case .notFound:
            return "The requested item was not found."
        case .alreadyExists:
            return "The item already exists."
        case .invalidFile(let detail):
            return "Invalid file: \(detail)"
        case .unreadableFile(let detail):
            return "Unreadable file: \(detail)"
        case .checksumMismatch(let expected, let actual):
            return "Checksum mismatch (expected \(expected), got \(actual))."
        case .network(let detail):
            return "Network error: \(detail)"
        case .sourceUnavailable(let detail):
            return "Source unavailable: \(detail)"
        case .downloadFailed(let detail):
            return "Download failed: \(detail)"
        case .emulatorUnavailable(let detail):
            return "Emulator unavailable: \(detail)"
        case .emulatorLaunchFailed(let detail):
            return "Could not launch emulator: \(detail)"
        case .persistence(let detail):
            return "Persistence error: \(detail)"
        }
    }
}