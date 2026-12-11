import SwiftUI

struct GameArtworkView: View {
    let game: Game
    let tokens: ThemeTokens
    let aspectRatio: CGFloat

    private var artworkURL: URL? {
        game.caseArtworkURL ?? game.artworkURL
    }

    var body: some View {
        ZStack {
            if let artworkURL {
                AsyncImage(url: artworkURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    placeholder
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(aspectRatio, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 18))
            } else {
                placeholder
            }
        }
    }

    private var placeholder: some View {
        ZStack {
            tokens.surface
            Text(systemInitials)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(tokens.accent)
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(aspectRatio, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var systemInitials: String {
        SystemCatalog.system(id: game.systemID)?.name.prefix(2).uppercased() ?? "??"
    }
}