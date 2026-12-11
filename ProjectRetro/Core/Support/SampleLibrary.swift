import Foundation

/// Demo library content so the console UI is usable on first launch. These
/// entries intentionally have no ROM files; they are clearly labelled samples
/// and can be removed from the library.
public enum SampleLibrary {
    public static let games: [Game] = [
        Game(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            title: "Demo Pocket",
            systemID: "gb",
            summary: "Sample entry. Import your own game to replace it.",
            region: "World",
            isFavorite: true,
            playtimeMilliseconds: 120_000,
            lastPlayedAt: Date().addingTimeInterval(-3600)
        ),
        Game(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
            title: "Demo Castle",
            systemID: "gbc",
            summary: "Sample entry. Import your own game to replace it.",
            region: "World",
            playtimeMilliseconds: 60_000,
            lastPlayedAt: Date().addingTimeInterval(-7200)
        ),
        Game(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
            title: "Demo Rally",
            systemID: "gba",
            summary: "Sample entry. Import your own game to replace it.",
            region: "USA",
            isFavorite: true,
            playtimeMilliseconds: 300_000,
            lastPlayedAt: Date().addingTimeInterval(-86_400)
        ),
        Game(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
            title: "Demo Puzzle",
            systemID: "snes",
            summary: "Sample entry. Import your own game to replace it.",
            region: "World",
            playtimeMilliseconds: 180_000
        ),
        Game(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000005")!,
            title: "Demo Storm",
            systemID: "ps1",
            summary: "Sample entry. Import your own game to replace it.",
            region: "Europe",
            playtimeMilliseconds: 90_000
        )
    ]
}