import SwiftUI

struct WidgetCard: View {
    let kind: WidgetKind
    let tokens: ThemeTokens
    var games: [Game] = []
    var downloads: [Download] = []
    var nowPlaying: Track?
    var isMusicPlaying: Bool = false
    var sourceCount: Int = 0

    var body: some View {
        WidgetView(
            kind: kind,
            tokens: tokens,
            games: games,
            downloads: downloads,
            nowPlaying: nowPlaying,
            isMusicPlaying: isMusicPlaying,
            sourceCount: sourceCount
        )
    }
}