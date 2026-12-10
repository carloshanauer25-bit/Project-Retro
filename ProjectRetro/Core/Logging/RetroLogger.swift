import Foundation

public enum LogLevel: String, Sendable {
    case debug
    case info
    case warn
    case error
}

/// Structured logging boundary. Implement with osLog/Logger or a file sink.
public protocol RetroLogger {
    func log(
        _ message: String,
        level: LogLevel,
        file: String,
        function: String,
        line: Int
    )
}