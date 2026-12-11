import Foundation

/// Console logger for prototypes and launch diagnostics. Production builds can
/// swap this for a redacted sink without changing callers.
public final class ConsoleLogger: RetroLogger {
    public init() {}

    public func log(_ message: String, level: LogLevel, file: String, function: String, line: Int) {
        let shortFile = (file as String).split(separator: "/").last.map(String.init) ?? file
        print("[\(String(describing: level).uppercased())] \(shortFile):\(line) \(function) — \(message)")
    }
}