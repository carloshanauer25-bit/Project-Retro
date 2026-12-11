import SwiftUI

struct EmulatorView: View {
    let container: AppContainer

    @State private var selectedGameID: UUID?
    @State private var selectedCoreID: String?
    @State private var saveStates: [SaveState] = []
    @State private var alertMessage: String?
    @State private var emulatorVersion = 0

    private var theme: Theme { ThemeCatalog.theme(id: container.settingsStore.settings.selectedThemeID) }
    private var tokens: ThemeTokens { theme.tokens ?? .fallback }
    private var games: [Game] { container.libraryStore.games() }
    private var cores: [EmulatorCore] { container.coreManager.availableCores }
    private var candidates: [CandidateCore] { CoreCatalog.candidates }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    runtimeStatus

                    if games.isEmpty {
                        emptyState
                    } else {
                        launchSection
                        candidatesSection
                        if let game = games.first(where: { $0.id == selectedGameID }) {
                            saveStatesSection(game)
                        }
                    }
                }
                .id(emulatorVersion)
                .padding(24)
            }
            .background(tokens.background)
            .navigationTitle("Emulator")
            .onAppear {
                emulatorVersion += 1
            }
            .task {
                refreshSaveStates()
            }
            .onChange(of: selectedGameID) { _ in
                refreshSaveStates()
            }
            .alert("Emulator", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Emulator")
                .font(.largeTitle)
                .fontWeight(.bold)
            Text("Play your way.")
                .font(.callout)
                .foregroundStyle(tokens.secondaryText)
        }
    }

    private var runtimeStatus: some View {
        let embedded = cores.filter { $0.capabilities.isEmbedded }
        return VStack(alignment: .leading, spacing: 8) {
            Text("Runtime status")
                .font(.headline)
            Text(embedded.isEmpty
                 ? "No embedded runtime is registered. The list below is a candidate registry, not a playable core."
                 : "\(embedded.count) embedded runtime(s) are available.")
                .font(.callout)
                .foregroundStyle(tokens.secondaryText)
            HStack(spacing: 8) {
                Image(systemName: "shield")
                    .foregroundStyle(tokens.warning)
                Text("Cores must be licensed and signed. No binaries are bundled in this build.")
                    .font(.caption)
                    .foregroundStyle(tokens.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private var launchSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Launch")
                .font(.headline)
            Picker("Game", selection: $selectedGameID) {
                ForEach(games) { game in
                    Text(game.title).tag(game.id as UUID?)
                }
            }
            .pickerStyle(.menu)

            Picker("Core", selection: $selectedCoreID) {
                ForEach(cores) { core in
                    Text("\(core.name) (\(core.version))").tag(core.id as String?)
                }
            }
            .pickerStyle(.menu)

            Button("Try runtime construction") {
                tryConstructRuntime()
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedGameID == nil)

            Button("Hand off to Manic Emu") {
                handOffToManic()
            }
            .buttonStyle(.bordered)
            .disabled(selectedGameID == nil)
        }
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private var candidatesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Core candidates")
                .font(.headline)
            ForEach(candidates) { candidate in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(candidate.name).font(.headline)
                        Spacer()
                        Text(candidate.isBundled ? "Bundled" : "Not bundled")
                            .font(.caption)
                            .foregroundStyle(candidate.isBundled ? tokens.success : tokens.warning)
                    }
                    Text(candidate.kind)
                        .font(.callout)
                    Text(candidate.supportedSystems.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(tokens.secondaryText)
                        .lineLimit(2)
                    Text(candidate.license)
                        .font(.caption)
                        .foregroundStyle(tokens.secondaryText)
                    Text(candidate.notes)
                        .font(.caption)
                        .foregroundStyle(tokens.secondaryText)
                }
                .padding(16)
                .background(tokens.surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 18))
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "gamecontroller")
                .font(.system(size: 34))
                .foregroundStyle(tokens.accent)
            Text("No games to launch")
                .font(.title3)
                .fontWeight(.semibold)
            Text("Import a game in the library first. The core registry is ready.")
                .font(.callout)
                .foregroundStyle(tokens.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func refreshSaveStates() {
        guard let gameID = selectedGameID else {
            saveStates = []
            return
        }
        do {
            saveStates = try container.saveStateStore.saveStates(for: gameID)
        } catch {
            saveStates = []
            alertMessage = error.localizedDescription
        }
    }

    private func deleteSaveState(_ state: SaveState) {
        do {
            try container.saveStateStore.delete(state)
            refreshSaveStates()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private func saveStatesSection(_ game: Game) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Save states")
                .font(.headline)
            Text(saveStates.isEmpty
                 ? "No save states yet. Capturing one requires a running emulator runtime."
                 : "\(saveStates.count) save state(s) for \(game.title).")
                .font(.callout)
                .foregroundStyle(tokens.secondaryText)

            if saveStates.isEmpty {
                Text("Runtime capture is not wired in this build.")
                    .font(.caption)
                    .foregroundStyle(tokens.secondaryText)
            } else {
                ForEach(saveStates) { state in
                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(state.note ?? "Save state")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Text(state.createdAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(tokens.secondaryText)
                        }
                        Spacer()
                        Button("Delete", role: .destructive) {
                            deleteSaveState(state)
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
        }
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func handOffToManic() {
        guard let gameID = selectedGameID else {
            alertMessage = "Choose a game first."
            return
        }
        let files = container.libraryStore.files().filter { $0.gameID == gameID }
        guard let file = files.first else {
            alertMessage = "Attach a game file first."
            return
        }
        guard let game = games.first(where: { $0.id == gameID }) else {
            alertMessage = "Choose a game first."
            return
        }

        Task { @MainActor in
            do {
                let result = try await CompanionEmulator.manicEmu.launch(
                    EmulationTarget(gameID: game.id, fileURL: file.url, systemID: game.systemID)
                )
                switch result {
                case .launched:
                    alertMessage = "Handing \(file.displayName) to Manic Emu. If it does not open, open Manic Emu and import the file manually."
                case .requiresManualLaunch:
                    alertMessage = "Manic Emu did not accept the handoff. Open Manic Emu and import \(file.displayName) manually."
                }
            } catch {
                alertMessage = error.localizedDescription
            }
        }
    }

    private func tryConstructRuntime() {
        guard let coreID = selectedCoreID,
              let core = container.coreManager.core(for: coreID)
        else {
            alertMessage = "Choose a core first."
            return
        }
        do {
            let runtime = try container.coreManager.makeRuntime(for: core)
            _ = runtime
            alertMessage = "Runtime created for \(core.name). No video/audio bridge is wired in this build."
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }
}