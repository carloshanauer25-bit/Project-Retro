import Foundation

/// Registry-only core manager. `makeRuntime` intentionally throws until a
/// signed build supplies an embedded runtime or an approved adapter launch.
public final class CoreRegistryManager: CoreManager, @unchecked Sendable {
    public init() {}

    public var availableCores: [EmulatorCore] {
        CoreCatalog.registeredCores()
    }

    public func core(for identifier: String) -> EmulatorCore? {
        availableCores.first { $0.id == identifier }
    }

    public func makeRuntime(for core: EmulatorCore) throws -> any EmulatorCoreRuntime {
        guard core.capabilities.isEmbedded else {
            throw AppError.emulatorUnavailable("No embedded runtime is registered for \(core.name).")
        }
        throw AppError.emulatorUnavailable("The runtime for \(core.name) is not implemented in this build.")
    }
}