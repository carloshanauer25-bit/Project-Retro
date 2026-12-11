import SwiftUI

/// Composition root for Prototype 0.1. Concrete implementations are created
/// once and injected into views; protocols remain the service boundary.
public final class AppContainer: DependencyContainer {
    public let database: any Database
    public let fileStorage: any FileStorage
    public let networkClient: any NetworkClient
    public let logger: any RetroLogger
    public let libraryStore: any LibraryStore
    public let settingsStore: JSONSettingsStore
    public let musicStore: any MusicStore
    public let musicPlayer: MusicPlayer
    public let saveStateStore: any SaveStateStore
    public let sourceManager: any SourceManager
    public let downloadManager: DownloadManager
    public let coreManager: any CoreManager

    public init() {
        let logger = ConsoleLogger()
        let storage = ManagedFileStorage()
        let database = JSONFileDatabase()
        self.database = database
        self.fileStorage = storage
        self.networkClient = URLSessionNetworkClient()
        self.logger = logger
        self.settingsStore = JSONSettingsStore()
        self.libraryStore = JSONLibraryStore(fileStorage: storage, database: database, logger: logger)
        self.musicStore = JSONMusicStore(fileStorage: storage)
        self.musicPlayer = MusicPlayer()
        self.saveStateStore = JSONSaveStateStore()
        self.sourceManager = JSONSourceManager(
            network: networkClient,
            sources: settingsStore.settings.sources
        )
        self.downloadManager = DownloadManager(
            libraryStore: libraryStore,
            network: networkClient
        )
        self.coreManager = CoreRegistryManager()
    }

    /// Seeds demo entries on first launch, once. Real imports are never
    /// replaced by the seed.
    public func bootstrap() {
        guard !settingsStore.settings.seededDemoData else { return }
        if libraryStore.games().isEmpty {
            do {
                try libraryStore.replaceGames(SampleLibrary.games)
                settingsStore.update { $0.seededDemoData = true }
            } catch {
                // Leave the flag false so a failed seed can be retried later.
            }
        } else {
            settingsStore.update { $0.seededDemoData = true }
        }
    }
}