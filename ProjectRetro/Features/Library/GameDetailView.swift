import SwiftUI

struct GameDetailView: View {
    let container: AppContainer
    let gameID: UUID
    let settingsStore: JSONSettingsStore

    @State private var isImportingArtwork = false
    @State private var isAttachingFile = false
    @State private var showEdit = false
    @State private var showEmulator = false
    @State private var showRemoveConfirmation = false
    @State private var alertMessage: String?
    @State private var refreshToken = 0

    private var theme: Theme { ThemeCatalog.theme(id: settingsStore.settings.selectedThemeID) }
    private var tokens: ThemeTokens { theme.tokens ?? .fallback }
    private var game: Game? { container.libraryStore.game(id: gameID) }
    private var files: [GameFile] { container.libraryStore.files().filter { $0.gameID == gameID } }
    private var collections: [GameCollection] { container.libraryStore.collections() }

    private func collections(for game: Game) -> [GameCollection] {
        collections.filter { collection in
            container.libraryStore.games(in: collection.id).contains { $0.id == game.id }
        }
    }

    private func isIn(_ game: Game, collection: GameCollection) -> Bool {
        container.libraryStore.games(in: collection.id).contains { $0.id == game.id }
    }

    private func toggleCollection(_ collection: GameCollection, for game: Game) {
        do {
            if isIn(game, collection: collection) {
                try container.libraryStore.removeGameFromCollection(gameID: game.id, collectionID: collection.id)
            } else {
                try container.libraryStore.addGameToCollection(gameID: game.id, collectionID: collection.id)
            }
            refreshToken += 1
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    var body: some View {
        Group {
            if let game {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        GameArtworkView(game: game, tokens: tokens, aspectRatio: 16 / 9)
                        Text(game.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text(systemName(game))
                            .font(.callout)
                            .foregroundStyle(tokens.secondaryText)
                        if let summary = game.summary, !summary.isEmpty {
                            Text(summary)
                        }
                        playCard(game)
                        emulatorSection(game)
                        filesSection(files)
                        actionsSection(game)
                    }
                    .padding(24)
                }
                .id(refreshToken)
                .background(tokens.background)
                .navigationTitle(game.title)
                .navigationBarTitleDisplayMode(.inline)
                .sheet(isPresented: $showEdit) {
                    GameEditView(container: container, game: game)
                        .onDismiss { refreshToken += 1 }
                }
                .sheet(isPresented: $showEmulator) {
                    EmulatorView(container: container)
                }
                .fileImporter(isPresented: $isAttachingFile, allowsMultipleSelection: false) { result in
                    handleAttachFile(result)
                }
                .fileImporter(isPresented: $isImportingArtwork, allowedContentTypes: [.image], allowsMultipleSelection: false) { result in
                    handleArtwork(result)
                }
                .alert("Game", isPresented: alertBinding) {
                    Button("OK", role: .cancel) { alertMessage = nil }
                } message: {
                    Text(alertMessage ?? "")
                }
                .confirmationDialog("Remove game?", isPresented: $showRemoveConfirmation, titleVisibility: .visible) {
                    Button("Remove", role: .destructive) {
                        if let game {
                            removeGame(game)
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("The game and its managed files will be removed from this device.")
                }
            } else {
                ContentUnavailableView("Game not found", systemImage: "questionmark.folder")
            }
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }

    private func emulatorSection(_ game: Game) -> some View {
        let selectedCore = game.preferredEmulatorCoreID.flatMap { container.coreManager.core(for: $0) }
        return VStack(alignment: .leading, spacing: 8) {
            Text("Emulator")
                .font(.headline)
            if let core = selectedCore {
                Text(core.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text("Core \(core.version)")
                    .font(.caption)
                    .foregroundStyle(tokens.secondaryText)
                Text("License \(core.license)")
                    .font(.caption)
                    .foregroundStyle(tokens.secondaryText)
            } else {
                Text("No core selected for this game.")
                    .font(.callout)
                    .foregroundStyle(tokens.secondaryText)
                Menu("Select core") {
                    ForEach(container.coreManager.availableCores) { core in
                        Button(core.name) {
                            var updated = game
                            updated.preferredEmulatorCoreID = core.id
                            updated.updatedAt = Date()
                            do {
                                try container.libraryStore.updateGame(updated)
                                refreshToken += 1
                            } catch {
                                alertMessage = error.localizedDescription
                            }
                        }
                    }
                }
                .buttonStyle(.bordered)
            }
            Text("No embedded runtime is bundled in this build. Candidate cores are registry entries and need licensing, packaging, and a runtime bridge before play.")
                .font(.caption)
                .foregroundStyle(tokens.secondaryText)
            Button("Open emulator registry") {
                showEmulator = true
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func playCard(_ game: Game) -> some View {
        let core = game.preferredEmulatorCoreID.flatMap { container.coreManager.core(for: $0) }
        return VStack(alignment: .leading, spacing: 8) {
            Text("Play")
                .font(.title2)
                .fontWeight(.bold)
            Text(game.fileIDs.isEmpty
                 ? "Import a game file to unlock playback."
                 : core == nil
                    ? "No emulator core is configured yet. The library and home are ready."
                    : "Core selected. The runtime is not available in this build.")
            Button(game.fileIDs.isEmpty ? "Attach a game file" : (core == nil ? "Emulator unavailable" : "Open emulator registry")) {
                if game.fileIDs.isEmpty {
                    isAttachingFile = true
                } else if core == nil {
                    alertMessage = "No emulator core is configured yet."
                } else {
                    showEmulator = true
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func filesSection(_ files: [GameFile]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Files (\(files.count))")
                    .font(.headline)
                Spacer()
                Button("Add file") {
                    isAttachingFile = true
                }
                .buttonStyle(.bordered)
            }
            if files.isEmpty {
                Text("No files imported.")
                    .foregroundStyle(tokens.secondaryText)
            } else {
                ForEach(files) { file in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(file.displayName)
                                .font(.subheadline)
                                .lineLimit(1)
                            Text(file.format.uppercased())
                                .font(.caption)
                                .foregroundStyle(tokens.secondaryText)
                            Text(ByteCountFormatter.string(fromByteCount: file.sizeBytes, countStyle: .file))
                                .font(.caption)
                                .foregroundStyle(tokens.secondaryText)
                        }
                        Spacer()
                        Text(file.isManagedCopy ? "Managed" : "Original")
                            .font(.caption)
                            .foregroundStyle(tokens.secondaryText)
                    }
                }
            }
        }
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func actionsSection(_ game: Game) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Actions")
                .font(.headline)
            if let gameCollections = collections(for: game), !gameCollections.isEmpty {
                Text("Collections")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                ForEach(gameCollections) { collection in
                    HStack {
                        Text(collection.name)
                        Spacer()
                        Button("Remove", role: .destructive) {
                            toggleCollection(collection, for: game)
                        }
                        .buttonStyle(.borderless)
                    }
                    .font(.subheadline)
                }
            }
            Menu("Collections") {
                if collections.isEmpty {
                    Text("No collections yet")
                } else {
                    ForEach(collections) { collection in
                        Button(isIn(game, collection: collection)
                                ? "Remove from \(collection.name)"
                                : "Add to \(collection.name)") {
                            toggleCollection(collection, for: game)
                        }
                    }
                }
            }
            .buttonStyle(.bordered)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 16) {
                Button("Add case art") {
                    isImportingArtwork = true
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)

                Button("Mark 10 minutes played") {
                    do {
                        try container.libraryStore.recordPlayTime(milliseconds: 600_000, for: game.id)
                        refreshToken += 1
                    } catch {
                        alertMessage = error.localizedDescription
                    }
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)

                Button("Edit") {
                    showEdit = true
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)

                Button("Remove game", role: .destructive) {
                    showRemoveConfirmation = true
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func removeGame(_ game: Game) {
        do {
            try container.libraryStore.removeGame(id: game.id)
            alertMessage = "Game removed."
            refreshToken += 1
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private func handleAttachFile(_ result: Result<URL, Error>) {
        if case .success(let url) = result {
            do {
                switch try container.libraryStore.attachFile(from: url, displayName: nil, to: gameID) {
                case .added(let game):
                    alertMessage = "\(game.title) now has \(game.fileIDs.count) file(s)."
                    refreshToken += 1
                case .duplicate(let existing):
                    alertMessage = "This file is already attached to \(existing.title)."
                }
            } catch {
                alertMessage = error.localizedDescription
            }
        } else if case .failure(let error) = result {
            alertMessage = error.localizedDescription
        }
    }

    private func handleArtwork(_ result: Result<URL, Error>) {
        if case .success(let url) = result {
            do {
                try container.libraryStore.setCaseArtwork(url, for: gameID)
                alertMessage = "Case art updated."
                refreshToken += 1
            } catch {
                alertMessage = error.localizedDescription
            }
        } else if case .failure(let error) = result {
            alertMessage = error.localizedDescription
        }
    }

    private func systemName(_ game: Game) -> String {
        SystemCatalog.system(id: game.systemID)?.name ?? "Unknown system"
    }
}