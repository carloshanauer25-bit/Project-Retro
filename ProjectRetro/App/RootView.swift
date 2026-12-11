import SwiftUI

struct RootView: View {
    @ObservedObject var settingsStore: JSONSettingsStore
    let container: AppContainer

    private var settings: AppSettings { settingsStore.settings }

    var body: some View {
        TabView {
            HomeView(
                container: container,
                settings: settings,
                settingsStore: settingsStore,
                downloadManager: container.downloadManager,
                musicPlayer: container.musicPlayer
            )
            .tabItem { Label("Home", systemImage: "house") }

            LibraryView(container: container, settings: settings, settingsStore: settingsStore)
                .tabItem { Label("Library", systemImage: "library") }

            DiscoverView(
                container: container,
                settingsStore: settingsStore,
                downloadManager: container.downloadManager
            )
            .tabItem { Label("Discover", systemImage: "magnifyingglass") }

            MusicView(
                container: container,
                settingsStore: settingsStore,
                player: container.musicPlayer
            )
            .tabItem { Label("Music", systemImage: "music.note") }

            EmulatorView(container: container)
                .tabItem { Label("Emulator", systemImage: "gamecontroller") }

            SettingsView(container: container, settingsStore: settingsStore)
                .tabItem { Label("Settings", systemImage: "gear") }
        }
    }
}