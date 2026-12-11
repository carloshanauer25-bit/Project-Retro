import SwiftUI

struct GameTileView: View {
    let game: Game
    let tokens: ThemeTokens

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GameArtworkView(game: game, tokens: tokens, aspectRatio: 1)
            VStack(alignment: .leading, spacing: 4) {
                Text(game.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .lineLimit(2)
                Text(SystemCatalog.system(id: game.systemID)?.name ?? "Unknown system")
                    .font(.caption2)
                    .foregroundStyle(tokens.secondaryText)
                    .lineLimit(1)
            }
        }
    }
}