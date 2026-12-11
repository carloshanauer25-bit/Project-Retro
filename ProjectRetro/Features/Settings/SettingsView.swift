import Foundation
import SwiftUI

struct SettingsView: View {
    let container: AppContainer
    @ObservedObject var settingsStore: JSONSettingsStore

    @State private var showReset = false
    @State private var alertMessage: String?

    private var theme: Theme { ThemeCatalog.theme(id: settingsStore.settings.selectedThemeID) }
    private var tokens: ThemeTokens { theme.tokens ?? .fallback }

    var body: some View {
        NavigationStack {
            Form {
                Section("Home") {
                    Picker("Layout", selection: layoutBinding) {
                        ForEach(LayoutCatalog.all, id: \.id) { layout in
                            Text(layout.name).tag(layout.id)
                        }
                    }
                    Picker("Theme", selection: themeBinding) {
                        ForEach(ThemeCatalog.all(), id: \.id) { theme in
                            Text(theme.name).tag(theme.id)
                        }
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: "0.1.0")
                    Text("No emulator binaries, cores, or ROMs are bundled. The emulator candidates and their published licenses are listed below for attribution and integration planning.")
                    EmulatorLicenseSection()
                    DisclosureGroup("System coverage (\(SystemCoverageCatalog.entries.count) systems)") {
                        SystemCoverageSection()
                    }
                    DisclosureGroup("What you still need to play (\(PlayRequirementsCatalog.entries.count) systems)") {
                        PlayRequirementsSection()
                    }
                }

                Section {
                    Button("Reset to sample library", role: .destructive) {
                        showReset = true
                    }
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog("Reset the library?", isPresented: $showReset) {
                Button("Reset", role: .destructive) {
                    do {
                        try container.libraryStore.reset()
                        try container.libraryStore.replaceGames(SampleLibrary.games)
                        settingsStore.update { $0.seededDemoData = true }
                        NotificationCenter.default.post(name: .libraryDidChange, object: nil)
                        alertMessage = "Sample library restored."
                    } catch {
                        alertMessage = error.localizedDescription
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes your games and restores the five sample entries.")
            }
            .alert("Settings", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
        .background(tokens.background)
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { isPresented in
                if !isPresented {
                    alertMessage = nil
                }
            }
        )
    }

    private var layoutBinding: Binding<String> {
        Binding(
            get: { settingsStore.settings.selectedLayoutID },
            set: { newValue in
                settingsStore.update { $0.selectedLayoutID = newValue }
            }
        )
    }

    private var themeBinding: Binding<String> {
        Binding(
            get: { settingsStore.settings.selectedThemeID },
            set: { newValue in
                settingsStore.update { $0.selectedThemeID = newValue }
            }
        )
    }
}