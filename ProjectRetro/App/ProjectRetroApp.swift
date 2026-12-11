import SwiftUI

@main
struct ProjectRetroApp: App {
    @State private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView(container: container, settingsStore: container.settingsStore)
                .task {
                    container.bootstrap()
                }
        }
    }
}