import Foundation

/// Execution interface for one embedded core.
///
/// This is the brief's conceptual `EmulatorCore` protocol, renamed to avoid
/// colliding with the `EmulatorCore` registry model. Real C/C++ cores need
/// adapters; the exact functions may differ.
public protocol EmulatorCoreRuntime: AnyObject {
    var identifier: String { get }
    var supportedSystems: [String] { get }

    func initialize() throws
    func loadGame(from url: URL) throws
    func runFrame()
    func reset()
    func stop()
    func saveState() throws -> Data
    func loadState(_ data: Data) throws
}