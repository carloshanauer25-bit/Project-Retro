import SwiftUI

struct MusicView: View {
    let container: AppContainer
    let settingsStore: JSONSettingsStore
    @ObservedObject var player: MusicPlayer

    @State private var isImporting = false
    @State private var showNewPlaylist = false
    @State private var alertMessage: String?
    @State private var refreshToken = 0

    private var theme: Theme { ThemeCatalog.theme(id: settingsStore.settings.selectedThemeID) }
    private var tokens: ThemeTokens { theme.tokens ?? .fallback }
    private var tracks: [Track] { container.musicStore.tracks() }
    private var playlists: [Playlist] { container.musicStore.playlists() }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if player.nowPlaying != nil {
                    miniPlayer
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        nowPlayingCard

                        if tracks.isEmpty {
                            emptyState
                        } else {
                            librarySection
                            playlistsSection
                        }
                    }
                    .padding(24)
                }
                .id(refreshToken)
                .background(tokens.background)
            }
            .navigationTitle("Music")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isImporting = true
                    } label: {
                        Label("Import music", systemImage: "plus")
                    }
                }
            }
            .fileImporter(isPresented: $isImporting, allowedContentTypes: [.audio], allowsMultipleSelection: false) { result in
                handleImport(result)
            }
            .sheet(isPresented: $showNewPlaylist) {
                NewPlaylistView(container: container) {
                    showNewPlaylist = false
                    refresh()
                }
            }
            .alert("Music", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private var miniPlayer: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(player.nowPlaying?.title ?? "No track")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                Text(player.nowPlaying?.artist ?? "Local library")
                    .font(.caption)
                    .foregroundStyle(tokens.secondaryText)
                    .lineLimit(1)
            }
            Spacer()
            Button {
                player.playPrevious()
            } label: {
                Image(systemName: "gobackward")
            }
            .buttonStyle(.plain)
            Button {
                player.toggle()
            } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.headline)
            }
            .buttonStyle(.plain)
            Button {
                player.playNext()
            } label: {
                Image(systemName: "goforward")
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private var nowPlayingCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let track = player.nowPlaying {
                Text("Now playing")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(tokens.secondaryText)
                Text(track.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .lineLimit(2)
                Text(track.artist ?? "Unknown artist")
                    .font(.callout)
                    .foregroundStyle(tokens.secondaryText)
                HStack(spacing: 16) {
                    Button {
                        player.playPrevious()
                    } label: {
                        Image(systemName: "gobackward")
                    }
                    .buttonStyle(.bordered)
                    Button {
                        player.toggle()
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .frame(width: 34, height: 34)
                    }
                    .buttonStyle(.borderedProminent)
                    Button {
                        player.playNext()
                    } label: {
                        Image(systemName: "goforward")
                    }
                    .buttonStyle(.bordered)
                }
                Slider(
                    value: Binding(
                        get: { player.currentTime },
                        set: { player.seek(to: $0) }
                    ),
                    in: 0...max(player.duration, 1)
                )
                HStack {
                    Text(formatTime(player.currentTime))
                    Spacer()
                    Text(formatTime(player.duration))
                }
                .font(.caption)
                .foregroundStyle(tokens.secondaryText)
            } else {
                Text("No track selected")
                    .font(.title3)
                    .fontWeight(.semibold)
                Text("Choose a track from the library to start playback.")
                    .font(.callout)
                    .foregroundStyle(tokens.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private var librarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Library")
                .font(.title2)
                .fontWeight(.bold)
            ForEach(tracks) { track in
                trackRow(track)
            }
        }
    }

    private func trackRow(_ track: Track) -> some View {
        HStack(spacing: 16) {
            Button {
                if let index = tracks.firstIndex(where: { $0.id == track.id }) {
                    player.play(tracks: tracks, start: index)
                }
            } label: {
                Image(systemName: "play.fill")
                    .frame(width: 34, height: 34)
                    .background(tokens.accent.opacity(0.18), in: Circle())
                    .foregroundStyle(tokens.accent)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(track.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                Text(track.artist ?? "Unknown artist")
                    .font(.caption)
                    .foregroundStyle(tokens.secondaryText)
                    .lineLimit(1)
            }
            Spacer()
            Menu {
                if playlists.isEmpty {
                    Text("No playlists yet")
                } else {
                    ForEach(playlists) { playlist in
                        Button(playlist.name) {
                            do {
                                try container.musicStore.addTrackToPlaylist(trackID: track.id, playlistID: playlist.id)
                                refresh()
                            } catch {
                                alertMessage = error.localizedDescription
                            }
                        }
                    }
                }
            } label: {
                Image(systemName: "music.note.list")
                    .foregroundStyle(tokens.secondaryText)
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private var playlistsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Playlists")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button {
                    showNewPlaylist = true
                } label: {
                    Label("New playlist", systemImage: "plus")
                        .font(.callout)
                }
                .buttonStyle(.plain)
            }

            if playlists.isEmpty {
                Text("No playlists yet. Create one to group a selection.")
                    .font(.callout)
                    .foregroundStyle(tokens.secondaryText)
            } else {
                ForEach(playlists) { playlist in
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(playlist.name)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Text("\(playlist.trackIDs.count) tracks")
                                .font(.caption)
                                .foregroundStyle(tokens.secondaryText)
                        }
                        Spacer()
                        let playlistTracks = tracks.filter { playlist.trackIDs.contains($0.id) }
                        Button {
                            guard !playlistTracks.isEmpty else { return }
                            player.play(tracks: playlistTracks, start: 0)
                        } label: {
                            Image(systemName: "play.fill")
                                .frame(width: 34, height: 34)
                                .background(tokens.accent.opacity(0.18), in: Circle())
                                .foregroundStyle(tokens.accent)
                        }
                        .buttonStyle(.plain)
                        .disabled(playlistTracks.isEmpty)
                        Button(role: .destructive) {
                            do {
                                try container.musicStore.removePlaylist(id: playlist.id)
                                refresh()
                            } catch {
                                alertMessage = error.localizedDescription
                            }
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(tokens.secondaryText)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(16)
                    .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "music.note")
                .font(.system(size: 34))
                .foregroundStyle(tokens.accent)
            Text("Your music library is empty")
                .font(.title3)
                .fontWeight(.semibold)
            Text("Import audio files you own. Tracks are copied into app-managed storage.")
                .font(.callout)
                .foregroundStyle(tokens.secondaryText)
                .multilineTextAlignment(.center)
            Button("Import music") {
                isImporting = true
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }

    private func refresh() {
        refreshToken += 1
    }

    private func handleImport(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            if case .failure(let error) = result {
                alertMessage = error.localizedDescription
            }
            return
        }
        do {
            let track = try container.musicStore.addTrack(from: url, displayName: nil)
            alertMessage = "\(track.title) was added to the music library."
            refresh()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private func formatTime(_ time: Double) -> String {
        guard time.isFinite, time >= 0 else { return "0:00" }
        let total = Int(time)
        return "\(total / 60):\(String(format: "%02d", total % 60))"
    }
}