import Combine
import SwiftUI

extension Notification.Name {
    static let libraryDidChange = Notification.Name("projectRetro.libraryDidChange")
}

struct LibraryView: View {
    let container: AppContainer
    let settings: AppSettings
    let settingsStore: JSONSettingsStore

    @State private var search = ""
    @State private var favoritesOnly = false
    @State private var isImporting = false
    @State private var alertMessage: String?
    @State private var collections: [GameCollection] = []
    @State private var selectedCollectionID: UUID?
    @State private var showNewGame = false
    @State private var showCollections = false
    @State private var libraryVersion = 0

    private var theme: Theme { ThemeCatalog.theme(id: settings.selectedThemeID) }
    private var tokens: ThemeTokens { theme.tokens ?? .fallback }
    private var games: [Game] { container.libraryStore.games() }

    private var baseGames: [Game] {
        guard let selectedCollectionID, collections.contains(where: { $0.id == selectedCollectionID }) else {
            return games
        }
        return container.libraryStore.games(in: selectedCollectionID)
    }

    private var filteredGames: [Game] {
        baseGames.filter { game in
            let matchesSearch = search.isEmpty
                || game.title.localizedStandardContains(search)
                || (SystemCatalog.system(id: game.systemID)?.name ?? "").localizedStandardContains(search)
            let matchesFavorites = !favoritesOnly || game.isFavorite
            return matchesSearch && matchesFavorites
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    searchField
                    collectionFilter

                    if filteredGames.isEmpty {
                        emptyState
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 16)], spacing: 16) {
                            ForEach(filteredGames) { game in
                                NavigationLink {
                                    GameDetailView(container: container, gameID: game.id, settingsStore: settingsStore)
                                } label: {
                                    GameCardView(game: game, tokens: tokens)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .id(libraryVersion)
                .padding(24)
            }
            .background(tokens.background)
            .navigationTitle("Library")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Import games") {
                            isImporting = true
                        }
                        Button("New game") {
                            showNewGame = true
                        }
                        Divider()
                        ForEach(collections) { collection in
                            Button(collection.name) {
                                selectedCollectionID = collection.id
                            }
                        }
                        Button("New collection") {
                            showCollections = true
                        }
                    } label: {
                        Label("Library", systemImage: "ellipsis.circle")
                    }
                }
            }
            .fileImporter(isPresented: $isImporting, allowsMultipleSelection: false) { result in
                handleImport(result)
            }
            .sheet(isPresented: $showNewGame) {
                NewGameView(container: container) {
                    collections = container.libraryStore.collections()
                }
            }
            .sheet(isPresented: $showCollections) {
                CollectionsView(
                    container: container,
                    onDone: {
                        collections = container.libraryStore.collections()
                    }
                )
            }
            .onReceive(NotificationCenter.default.publisher(for: .libraryDidChange)) { _ in
                refreshCollections()
            }
            .onAppear {
                refreshCollections()
            }
            .onChange(of: collections) { newCollections in
                if let selectedCollectionID,
                   !newCollections.contains(where: { $0.id == selectedCollectionID })
                {
                    selectedCollectionID = nil
                }
            }
            .alert("Library", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private var searchField: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(tokens.secondaryText)
                TextField("Search games", text: $search)
                    .textFieldStyle(.plain)
                    .autocorrectionDisabled()
                if !search.isEmpty {
                    Button {
                        search = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(tokens.secondaryText)
                }
            }
            .padding(16)
            .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))

            HStack {
                Button {
                    favoritesOnly.toggle()
                } label: {
                    Label(favoritesOnly ? "All games" : "Favorites", systemImage: favoritesOnly ? "star.fill" : "star")
                }
                .buttonStyle(.plain)
                .foregroundStyle(favoritesOnly ? tokens.accent : tokens.secondaryText)
                Spacer()
            }
        }
    }

    private var collectionFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button("All") {
                    selectedCollectionID = nil
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(selectedCollectionID == nil ? tokens.accent : tokens.surface, in: Capsule())
                .foregroundStyle(selectedCollectionID == nil ? tokens.background : tokens.primaryText)

                ForEach(collections) { collection in
                    Button(collection.name) {
                        selectedCollectionID = collection.id
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(selectedCollectionID == collection.id ? tokens.accent : tokens.surface, in: Capsule())
                    .foregroundStyle(selectedCollectionID == collection.id ? tokens.background : tokens.primaryText)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "gamecontroller")
                .font(.system(size: 34))
                .foregroundStyle(tokens.accent)
            let collectionEmpty = selectedCollectionID != nil && baseGames.isEmpty
            Text(games.isEmpty
                 ? "Your library is empty"
                 : collectionEmpty
                    ? "No games in this collection"
                    : "No games match this search")
                .font(.title3)
                .fontWeight(.semibold)
            Text(games.isEmpty
                 ? "Import a game you own. Files are copied and checked for duplicates."
                 : collectionEmpty
                    ? "Add games to this collection from the library or collection tools."
                    : "Try a different search, or clear the filters to see the full library.")
                .font(.callout)
                .foregroundStyle(tokens.secondaryText)
                .multilineTextAlignment(.center)
            if games.isEmpty {
                Button("Import games") {
                    isImporting = true
                }
                .buttonStyle(.borderedProminent)
            } else {
                Button("Clear filters") {
                    search = ""
                    favoritesOnly = false
                    selectedCollectionID = nil
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func refreshCollections() {
        libraryVersion += 1
        collections = container.libraryStore.collections()
        if let selectedCollectionID,
           !collections.contains(where: { $0.id == selectedCollectionID })
        {
            selectedCollectionID = nil
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }

    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            do {
                switch try container.libraryStore.importGame(from: url, displayName: nil) {
                case .added(let game):
                    alertMessage = "\(game.title) was added to the library."
                case .duplicate(let game):
                    alertMessage = "\(game.title) is already in the library."
                }
            } catch {
                alertMessage = error.localizedDescription
            }
        case .failure(let error):
            alertMessage = error.localizedDescription
        }
    }
}

struct GameCardView: View {
    let game: Game
    let tokens: ThemeTokens

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GameArtworkView(game: game, tokens: tokens, aspectRatio: 1)
            Text(game.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)
            Text(SystemCatalog.system(id: game.systemID)?.name ?? "Unknown system")
                .font(.caption)
                .foregroundStyle(tokens.secondaryText)
                .lineLimit(1)
        }
    }
}