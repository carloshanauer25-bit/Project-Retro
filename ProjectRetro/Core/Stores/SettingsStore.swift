import Combine
import Foundation

/// Settings persistence. The store is observable so the root tab view and
/// individual settings screens share one source of truth.
public protocol SettingsStore: AnyObject, ObservableObject {
    var settings: AppSettings { get set }
    func update(_ transform: (inout AppSettings) -> Void)
    func save() throws
    func reset() throws
}

public final class JSONSettingsStore: SettingsStore, ObservableObject {
    @Published public var settings: AppSettings
    private let store: JSONFileStore<AppSettings>

    public init() {
        let store = JSONFileStore<AppSettings>(fileName: "settings.json")
        self.store = store
        self.settings = store.load() ?? AppSettings()
    }

    public func update(_ transform: (inout AppSettings) -> Void) {
        var copy = settings
        transform(&copy)
        settings = copy
        try? store.save(settings)
    }

    public func save() throws {
        try store.save(settings)
    }

    public func reset() throws {
        try store.reset()
        settings = AppSettings()
    }
}