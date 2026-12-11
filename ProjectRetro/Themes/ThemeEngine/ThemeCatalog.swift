import Foundation

/// Built-in theme catalog. Themes are data: JSON manifests in the app bundle,
/// decoded into tokens. Views never hold color literals.
public enum ThemeCatalog {
    public static func all() -> [Theme] {
        let names = ["midnight", "paper"]
        let loaded: [Theme] = names.compactMap { name in
            guard let url = manifestURL(forResource: name),
                  let data = try? Data(contentsOf: url),
                  let manifest = try? JSONDecoder().decode(ThemeManifest.self, from: data)
            else { return nil }

            return Theme(
                id: manifest.id,
                name: manifest.name,
                version: manifest.version,
                author: manifest.author,
                isBuiltIn: true,
                manifestURL: url,
                tokens: ThemeTokens(
                    backgroundColor: ThemeColor(hex: manifest.backgroundColor),
                    surfaceColor: ThemeColor(hex: manifest.surfaceColor),
                    primaryTextColor: ThemeColor(hex: manifest.primaryTextColor),
                    secondaryTextColor: ThemeColor(hex: manifest.secondaryTextColor),
                    accentColor: ThemeColor(hex: manifest.accentColor),
                    successColor: ThemeColor(hex: manifest.successColor),
                    warningColor: ThemeColor(hex: manifest.warningColor),
                    errorColor: ThemeColor(hex: manifest.errorColor)
                )
            )
        }

        if loaded.count == names.count {
            return loaded
        }
        return fallback()
    }

    private static func manifestURL(forResource name: String) -> URL? {
        let subdirectories = ["DefaultThemes", "Resources/DefaultThemes"]
        for subdirectory in subdirectories {
            if let url = Bundle.main.url(forResource: name, withExtension: "json", subdirectory: subdirectory) {
                return url
            }
        }
        return nil
    }

    public static func theme(id: String) -> Theme {
        let themes = all()
        return themes.first { $0.id == id } ?? themes.first ?? fallback()[0]
    }

    private static func fallback() -> [Theme] {
        [
            Theme(
                id: "midnight",
                name: "Midnight",
                version: "1.0",
                author: "Project Retro",
                isBuiltIn: true,
                manifestURL: URL(fileURLWithPath: "/midnight.json"),
                tokens: .fallback
            ),
            Theme(
                id: "paper",
                name: "Paper",
                version: "1.0",
                author: "Project Retro",
                isBuiltIn: true,
                manifestURL: URL(fileURLWithPath: "/paper.json"),
                tokens: ThemeTokens(
                    backgroundColor: ThemeColor(hex: "#F4F1EA"),
                    surfaceColor: ThemeColor(hex: "#FFFFFF"),
                    primaryTextColor: ThemeColor(hex: "#16181D"),
                    secondaryTextColor: ThemeColor(hex: "#5B6270"),
                    accentColor: ThemeColor(hex: "#B8462C"),
                    successColor: ThemeColor(hex: "#276B4E"),
                    warningColor: ThemeColor(hex: "#85540C"),
                    errorColor: ThemeColor(hex: "#A93232")
                )
            )
        ]
    }
}