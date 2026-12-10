import Foundation

/// Owns core discovery, selection, and runtime construction.
/// Implementations must stay behind this boundary so SwiftUI never talks to
/// native core libraries directly.
public protocol CoreManager: Sendable {
    var availableCores: [EmulatorCore] { get }
    func core(for identifier: String) -> EmulatorCore?
    func makeRuntime(for core: EmulatorCore) throws -> any EmulatorCoreRuntime
}