import Foundation

/// Persistence boundary. SwiftData or SQLite is a later implementation choice.
public protocol Database {
    var isAvailable: Bool { get }
    func flush() throws
    func reset() throws
}