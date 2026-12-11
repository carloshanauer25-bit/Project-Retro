import SwiftUI

enum WidgetKind: String, CaseIterable, Sendable {
    case clock, recentlyPlayed, continuePlaying, achievements, playtime
    case gameSpotlight, downloads, calendar, imageGif, web
    case sourceDiscovery, libraryStats, nowPlaying

    var title: String {
        switch self {
        case .clock: return "Clock"
        case .recentlyPlayed: return "Recently played"
        case .continuePlaying: return "Continue playing"
        case .achievements: return "Achievements"
        case .playtime: return "Playtime"
        case .gameSpotlight: return "Game spotlight"
        case .downloads: return "Downloads"
        case .calendar: return "Calendar"
        case .imageGif: return "Image / GIF"
        case .web: return "Web"
        case .sourceDiscovery: return "Sources"
        case .libraryStats: return "Library stats"
        case .nowPlaying: return "Now playing"
        }
    }
}

struct WidgetView: View {
    let kind: WidgetKind
    let tokens: ThemeTokens
    var games: [Game] = []
    var downloads: [Download] = []
    var nowPlaying: Track?
    var isMusicPlaying: Bool = false
    var sourceCount: Int = 0

    private var mostRecentGame: Game? {
        games.filter { $0.lastPlayedAt != nil }
            .sorted { ($0.lastPlayedAt ?? .distantPast) > ($1.lastPlayedAt ?? .distantPast) }
            .first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(kind.title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(tokens.secondaryText)
            content
                .font(.title3)
                .fontWeight(.bold)
                .lineLimit(2)
            Text(detail)
                .font(.caption)
                .foregroundStyle(tokens.secondaryText)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(tokens.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder
    private var content: some View {
        switch kind {
        case .clock:
            Text(Date().formatted(date: .omitted, time: .shortened))
        case .calendar:
            Text(Date().formatted(date: .complete, time: .omitted))
        case .recentlyPlayed:
            if let recent = mostRecentGame {
                Text(recent.title)
            } else {
                Text("No history")
            }
        case .continuePlaying:
            let ready = games.filter { !$0.fileIDs.isEmpty }
            Text(ready.isEmpty ? "Nothing ready" : "\(ready.count) ready")
        case .achievements:
            Text("0 earned")
        case .playtime:
            let total = games.reduce(Int64(0)) { $0 + $1.playtimeMilliseconds }
            Text(playtimeText(total))
        case .gameSpotlight:
            if let game = games.first {
                GameArtworkView(game: game, tokens: tokens, aspectRatio: 16 / 9)
            } else {
                Text("No games yet")
            }
        case .downloads:
            let active = downloads.filter { !$0.isTerminal }
            if active.isEmpty {
                Text("All clear")
            } else if let job = active.first {
                Text("\(active.count) active")
            } else {
                Text("0 active")
            }
        case .imageGif:
            if let game = games.first {
                GameArtworkView(game: game, tokens: tokens, aspectRatio: 1)
            } else {
                Text("No artwork")
            }
        case .web:
            Text("Web widget")
        case .sourceDiscovery:
            Text("\(sourceCount) sources")
        case .libraryStats:
            Text("\(games.count) games")
        case .nowPlaying:
            if let track = nowPlaying {
                Text(track.title)
            } else {
                Text(isMusicPlaying ? "Playing" : "No music")
            }
        }
    }

    private var detail: String {
        switch kind {
        case .clock:
            return "Local time"
        case .calendar:
            return Date().formatted(date: .omitted, time: .omitted)
        case .recentlyPlayed:
            if let recent = mostRecentGame {
                return SystemCatalog.system(id: recent.systemID)?.name ?? recent.systemID.capitalized
            }
            return "Play a game to build history"
        case .continuePlaying:
            let ready = games.filter { !$0.fileIDs.isEmpty }
            return ready.isEmpty ? "Import a game file to continue" : "Choose a game from the library"
        case .achievements:
            return "RetroAchievements is not connected"
        case .playtime:
            return "Across your library"
        case .gameSpotlight:
            if let game = games.first {
                return SystemCatalog.system(id: game.systemID)?.name ?? "Unknown system"
            }
            return "Import a game to fill the spotlight"
        case .downloads:
            let active = downloads.filter { !$0.isTerminal }
            if active.isEmpty {
                return "All clear"
            }
            return "\(active.count) active"
        case .imageGif:
            return games.first.map { SystemCatalog.system(id: $0.systemID)?.name ?? "Game art" } ?? "Attach case art or artwork"
        case .web:
            return "A sandboxed web source would live here"
        case .sourceDiscovery:
            return sourceCount == 0 ? "Add a catalog source" : "Configured sources"
        case .libraryStats:
            return "\(games.filter { !$0.fileIDs.isEmpty }.count) with files"
        case .nowPlaying:
            if let track = nowPlaying {
                return track.artist ?? "Local library"
            }
            return "Import music to start listening"
        }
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