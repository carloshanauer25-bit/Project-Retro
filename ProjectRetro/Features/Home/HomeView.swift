import SwiftUI

struct HomeView: View {
    let container: AppContainer
    let settings: AppSettings
    let settingsStore: JSONSettingsStore
    @ObservedObject var downloadManager: DownloadManager
    @ObservedObject var musicPlayer: MusicPlayer

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var category: Category = .all
    @State private var showWidgetEditor = false
    @State private var homeVersion = 0

    private var theme: Theme { ThemeCatalog.theme(id: settings.selectedThemeID) }
    private var tokens: ThemeTokens { theme.tokens ?? .fallback }
    private var layout: HomeLayout { LayoutCatalog.layout(id: settings.selectedLayoutID) }
    private var games: [Game] { container.libraryStore.games() }

    enum Category: String, CaseIterable, Hashable {
        case all, recent, favorites

        var title: String {
            switch self {
            case .all: return "All"
            case .recent: return "Recent"
            case .favorites: return "Favorites"
            }
        }
    }

    private var filteredGames: [Game] {
        games.filter { game in
            switch category {
            case .all:
                return true
            case .recent:
                return game.lastPlayedAt != nil || game.playtimeMilliseconds > 0
            case .favorites:
                return game.isFavorite
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    categoryPills

                    if let featured = filteredGames.first {
                        featuredCard(featured)
                    }

                    if layout.kind == .nintendo3DS {
                        widgetStrip
                    }

                    if filteredGames.isEmpty {
                        emptyState
                    } else {
                        gameGrid
                    }
                }
                .id(homeVersion)
                .padding(24)
            }
            .background(tokens.background)
            .navigationBarHidden(true)
            .onAppear {
                homeVersion += 1
            }
            .sheet(isPresented: $showWidgetEditor) {
                WidgetEditorView(
                    placements: widgetPlacementsBinding,
                    tokens: tokens,
                    onDone: { }
                )
                .presentationDetents([.medium, .large])
            }
        }
    }

    private var widgetPlacementsBinding: Binding<[WidgetPlacement]> {
        Binding(
            get: { settingsStore.settings.widgetPlacements },
            set: { newValue in
                settingsStore.update { $0.widgetPlacements = newValue }
            }
        )
    }

    private var resolvedPlacements: [WidgetPlacement] {
        settings.widgetPlacements.isEmpty ? layout.widgetPlacements : settings.widgetPlacements
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Project Retro").font(.largeTitle).fontWeight(.bold)
                Text("Play your way.").font(.callout).foregroundStyle(tokens.secondaryText)
            }
            Spacer()
            Button {
                showWidgetEditor = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.headline)
                    .foregroundStyle(tokens.secondaryText)
                    .frame(width: 36, height: 36)
                    .background(tokens.surface, in: Circle())
            }
            .buttonStyle(.plain)
            Text(Date(), style: .time).font(.headline)
        }
    }

    private var categoryPills: some View {
        HStack(spacing: 8) {
            ForEach(Category.allCases, id: \.self) { item in
                Button(item.title) {
                    category = item
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(category == item ? tokens.accent : tokens.surface, in: Capsule())
                .foregroundStyle(category == item ? tokens.background : tokens.primaryText)
            }
        }
    }

    private func featuredCard(_ game: Game) -> some View {
        NavigationLink {
            GameDetailView(container: container, gameID: game.id, settingsStore: settingsStore)
        } label: {
            VStack(alignment: .leading, spacing: 16) {
                GameArtworkView(game: game, tokens: tokens, aspectRatio: 16 / 9)
                Text(game.title).font(.title).fontWeight(.bold)
                Text(systemName(game)).font(.callout).foregroundStyle(tokens.secondaryText)
                HStack {
                    Text(playtimeText(game.playtimeMilliseconds))
                    Spacer()
                    Text("Open").fontWeight(.semibold)
                }
                .font(.callout)
            }
            .padding(16)
            .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.75), value: category)
    }

    private var gameGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: CGFloat(layout.spacing)), count: max(2, layout.columns)),
            spacing: CGFloat(layout.spacing)
        ) {
            ForEach(filteredGames) { game in
                NavigationLink {
                    GameDetailView(container: container, gameID: game.id, settingsStore: settingsStore)
                } label: {
                    GameTileView(game: game, tokens: tokens)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var widgetStrip: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 16)], spacing: 16) {
            ForEach(resolvedPlacements) { placement in
                if let kind = WidgetKind(rawValue: placement.widgetType) {
                    WidgetCard(
                        kind: kind,
                        tokens: tokens,
                        games: games,
                        downloads: downloadManager.jobs,
                        nowPlaying: musicPlayer.nowPlaying,
                        isMusicPlaying: musicPlayer.isPlaying,
                        sourceCount: container.sourceManager.sources.count
                    )
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "gamecontroller")
                .font(.system(size: 34))
                .foregroundStyle(tokens.accent)
            Text(games.isEmpty ? "Your console is waiting" : "Nothing in this filter")
                .font(.title3)
                .fontWeight(.semibold)
            Text(games.isEmpty
                 ? "Import a game you own to fill the library."
                 : "Try another category, or clear the filter in the Library tab.")
                .font(.callout)
                .foregroundStyle(tokens.secondaryText)
                .multilineTextAlignment(.center)
            if !games.isEmpty {
                Button("All games") {
                    category = .all
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private func systemName(_ game: Game) -> String {
        SystemCatalog.system(id: game.systemID)?.name ?? "Unknown system"
    }

    private func playtimeText(_ milliseconds: Int64) -> String {
        guard milliseconds > 0 else { return "Not played yet" }
        let minutes = Int(milliseconds / 60_000)
        if minutes < 60 {
            return "\(minutes)m"
        }
        return "\(minutes / 60)h \(minutes % 60)m"
    }
}