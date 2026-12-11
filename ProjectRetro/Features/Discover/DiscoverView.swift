import SwiftUI

struct DiscoverView: View {
    let container: AppContainer
    let settingsStore: JSONSettingsStore
    @ObservedObject var downloadManager: DownloadManager

    @State private var query = ""
    @State private var results: [SourceGame] = []
    @State private var isSearching = false
    @State private var selectedSourceID: String?
    @State private var selectedGame: SourceGame?
    @State private var alertMessage: String?
    @State private var showAddSource = false

    private var theme: Theme { ThemeCatalog.theme(id: settingsStore.settings.selectedThemeID) }
    private var tokens: ThemeTokens { theme.tokens ?? .fallback }
    private var sources: [Source] { container.sourceManager.sources.filter(\.isEnabled) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchField

                if isSearching {
                    ProgressView()
                        .padding(24)
                } else if results.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            sourceFilters
                            ForEach(results) { game in
                                SourceGameRow(game: game, tokens: tokens) {
                                    selectedGame = game
                                }
                            }
                        }
                        .padding(24)
                    }
                    .background(tokens.background)
                }
            }
            .background(tokens.background)
            .navigationTitle("Discover")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSource = true
                    } label: {
                        Label("Add source", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        Task { await runSearch() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(isSearching)
                }
            }
            .sheet(item: $selectedGame) { game in
                SourceGameDetailView(
                    container: container,
                    downloadManager: downloadManager,
                    game: game
                )
            }
            .sheet(isPresented: $showAddSource) {
                AddSourceView(container: container, settingsStore: settingsStore)
            }
            .onChange(of: query) { newValue in
                Task { await runSearch() }
            }
            .onChange(of: settingsStore.settings.sources.count) { _ in
                Task { await runSearch() }
            }
            .task {
                container.sourceManager.updateSources(settingsStore.settings.sources)
                await runSearch()
            }
            .alert("Discover", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(tokens.secondaryText)
            TextField("Search games", text: $query)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(tokens.secondaryText)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    private var sourceFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button("All") {
                    selectedSourceID = nil
                    Task { await runSearch() }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(selectedSourceID == nil ? tokens.accent : tokens.surface, in: Capsule())
                .foregroundStyle(selectedSourceID == nil ? tokens.background : tokens.primaryText)

                ForEach(sources) { source in
                    Button(source.name) {
                        selectedSourceID = source.id
                        Task { await runSearch() }
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(selectedSourceID == source.id ? tokens.accent : tokens.surface, in: Capsule())
                    .foregroundStyle(selectedSourceID == source.id ? tokens.background : tokens.primaryText)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: sources.isEmpty ? "plus.circle" : "magnifyingglass")
                .font(.system(size: 34))
                .foregroundStyle(tokens.accent)
            Text(sources.isEmpty ? "No discovery sources yet" : "No games found")
                .font(.title3)
                .fontWeight(.semibold)
            Text(sources.isEmpty
                 ? "Add a JSON catalog source to search authorized game listings."
                 : "Try a different search or add another source.")
                .font(.callout)
                .foregroundStyle(tokens.secondaryText)
                .multilineTextAlignment(.center)
            if sources.isEmpty {
                Button("Add a source") {
                    showAddSource = true
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }

    private func runSearch() async {
        isSearching = true
        defer { isSearching = false }
        do {
            container.sourceManager.updateSources(settingsStore.settings.sources)
            if let selectedSourceID,
               let source = container.sourceManager.source(for: selectedSourceID) as? JSONCatalogSource
            {
                results = try await source.search(query: query)
            } else {
                results = try await container.sourceManager.search(query: query)
            }
        } catch {
            alertMessage = error.localizedDescription
        }
    }
}

struct SourceGameRow: View {
    let game: SourceGame
    let tokens: ThemeTokens
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(tokens.surface)
                    if let artworkURL = game.artworkURL {
                        AsyncImage(url: artworkURL) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Text(systemInitials)
                                .font(.headline)
                                .foregroundStyle(tokens.accent)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    } else {
                        Text(systemInitials)
                            .font(.headline)
                            .foregroundStyle(tokens.accent)
                    }
                }
                .frame(width: 64, height: 64)

                VStack(alignment: .leading, spacing: 4) {
                    Text(game.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    Text(systemName)
                        .font(.caption)
                        .foregroundStyle(tokens.secondaryText)
                    if let summary = game.summary, !summary.isEmpty {
                        Text(summary)
                            .font(.caption)
                            .foregroundStyle(tokens.secondaryText)
                            .lineLimit(2)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(tokens.secondaryText)
            }
            .padding(16)
            .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }

    private var systemName: String {
        guard let systemID = game.systemID,
              let system = SystemCatalog.system(id: systemID)
        else {
            return "Unknown system"
        }
        return system.name
    }

    private var systemInitials: String {
        guard let systemID = game.systemID,
              let system = SystemCatalog.system(id: systemID)
        else {
            return "??"
        }
        return String(system.name.prefix(2)).uppercased()
    }
}

struct SourceGameDetailView: View {
    let container: AppContainer
    @ObservedObject var downloadManager: DownloadManager
    let game: SourceGame

    @State private var alertMessage: String?

    private var theme: Theme { ThemeCatalog.theme(id: container.settingsStore.settings.selectedThemeID) }
    private var tokens: ThemeTokens { theme.tokens ?? .fallback }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let artworkURL = game.artworkURL {
                    AsyncImage(url: artworkURL) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 18).fill(tokens.surface)
                    }
                    .frame(maxWidth: .infinity)
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }

                Text(game.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text(systemName)
                    .font(.callout)
                    .foregroundStyle(tokens.secondaryText)
                if let summary = game.summary, !summary.isEmpty {
                    Text(summary)
                }
                HStack(spacing: 16) {
                    Text("License")
                        .font(.caption)
                        .foregroundStyle(tokens.secondaryText)
                    Text(game.license ?? "Unverified")
                        .font(.caption)
                    Spacer()
                    Text("Source")
                        .font(.caption)
                        .foregroundStyle(tokens.secondaryText)
                    Text(game.sourceID)
                        .font(.caption)
                }

                Button {
                    download()
                } label: {
                    Label(game.downloadURL == nil ? "No download link" : "Download", systemImage: "arrow.down.circle")
                }
                .buttonStyle(.borderedProminent)
                .disabled(game.downloadURL == nil)

                if !downloadJobs.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Downloads")
                            .font(.headline)
                        ForEach(downloadJobs) { job in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 8) {
                                    Text(job.status.label)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Text("\(Int((job.progress * 100).rounded()))%")
                                        .font(.caption)
                                        .foregroundStyle(tokens.secondaryText)
                                }
                                ProgressView(value: job.progress)
                                if let errorMessage = job.errorMessage, !errorMessage.isEmpty {
                                    Text(errorMessage)
                                        .font(.caption)
                                        .foregroundStyle(tokens.error)
                                }
                                HStack(spacing: 8) {
                                    if !job.isTerminal {
                                        Button("Cancel") {
                                            downloadManager.cancel(job.id)
                                        }
                                        .buttonStyle(.borderless)
                                    }
                                    if job.status == .failed || job.status == .cancelled {
                                        Button("Retry") {
                                            downloadManager.retry(job.id)
                                        }
                                        .buttonStyle(.borderless)
                                    }
                                }
                            }
                            .padding(16)
                            .background(tokens.surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 18))
                        }
                    }
                    .padding(16)
                    .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
                }

                if let job = downloadJobs.first(where: { $0.sourceGameID == game.id }) {
                    Text(job.status.label)
                        .font(.caption)
                        .foregroundStyle(tokens.secondaryText)
                }
            }
            .padding(24)
        }
        .navigationTitle(game.title)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Download", isPresented: alertBinding) {
            Button("OK", role: .cancel) { alertMessage = nil }
        } message: {
            Text(alertMessage ?? "")
        }
    }

    private var downloadJobs: [Download] {
        downloadManager.jobs.filter { $0.sourceGameID == game.id }
    }

    private func download() {
        guard game.downloadURL != nil else {
            alertMessage = "This catalog entry has no download URL."
            return
        }
        downloadManager.enqueue(game, sourceID: game.sourceID)
        alertMessage = "Download started. The library updates after checksum verification."
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }

    private var systemName: String {
        guard let systemID = game.systemID,
              let system = SystemCatalog.system(id: systemID)
        else {
            return "Unknown system"
        }
        return system.name
    }
}

private extension DownloadStatus {
    var label: String {
        switch self {
        case .queued: return "Queued"
        case .downloading: return "Downloading"
        case .paused: return "Paused"
        case .verifying: return "Verifying"
        case .extracting: return "Extracting"
        case .completed: return "Completed"
        case .failed: return "Failed"
        case .cancelled: return "Cancelled"
        }
    }
}

struct AddSourceView: View {
    let container: AppContainer
    let settingsStore: JSONSettingsStore

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var urlString = ""
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Source") {
                    TextField("Name", text: $name)
                    TextField("JSON catalog URL", text: $urlString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Picker("Type", selection: .constant(SourceType.jsonCatalog)) {
                        Text("JSON catalog").tag(SourceType.jsonCatalog)
                    }
                }
                Section("Template") {
                    Text("""
                    {"games": [
                      {"id": "example-1", "title": "Example Game", "system": "snes",
                       "artwork": "https://example.com/art.png",
                       "summary": "Authorized public listing",
                       "downloadURL": "https://example.com/game.zip",
                       "checksum": "sha256:...", "license": "freely licensed"}
                    ]}
                    """)
                        .font(.caption)
                        .monospaced()
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Add source")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        save()
                    }
                }
            }
            .alert("Source", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            alertMessage = "Give the source a name."
            return
        }
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = url.scheme,
              ["http", "https"].contains(scheme)
        else {
            alertMessage = "Enter a valid http or https catalog URL."
            return
        }
        let source = Source(
            id: UUID().uuidString,
            name: trimmedName,
            url: url,
            type: .jsonCatalog,
            isEnabled: true
        )
        settingsStore.update { $0.sources.append(source) }
        container.sourceManager.updateSources(settingsStore.settings.sources)
        dismiss()
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }
}