import Foundation

/// The systems the 0.1 library and sample data recognize. Core support is a
/// registry concern; this catalog only maps files to system identity.
public enum SystemCatalog {
    public static let all: [ConsoleSystem] = [
        ConsoleSystem(id: "gb", name: "Game Boy", supportedFormats: ["gb"], coreCompatibility: []),
        ConsoleSystem(id: "gbc", name: "Game Boy Color", supportedFormats: ["gbc"], coreCompatibility: []),
        ConsoleSystem(id: "gba", name: "Game Boy Advance", supportedFormats: ["gba"], coreCompatibility: []),
        ConsoleSystem(id: "nds", name: "Nintendo DS", supportedFormats: ["nds", "nro"], coreCompatibility: []),
        ConsoleSystem(id: "nes", name: "Nintendo Entertainment System", supportedFormats: ["nes"], coreCompatibility: []),
        ConsoleSystem(id: "snes", name: "Super Nintendo", supportedFormats: ["smc", "sfc"], coreCompatibility: []),
        ConsoleSystem(id: "ps1", name: "PlayStation", supportedFormats: ["pbp", "iso", "cso", "zso", "chd"], coreCompatibility: []),
        ConsoleSystem(id: "psp", name: "PlayStation Portable", supportedFormats: ["psp"], coreCompatibility: [])
    ]

    public static func system(id: String) -> ConsoleSystem? {
        all.first { $0.id == id }
    }

    public static func detectSystem(forExtension extension: String) -> String? {
        switch extension.lowercased() {
        case "gb":
            return "gb"
        case "gbc":
            return "gbc"
        case "gba":
            return "gba"
        case "nds", "nro":
            return "nds"
        case "nes":
            return "nes"
        case "smc", "sfc":
            return "snes"
        case "pbp", "iso", "cso", "zso", "chd":
            return "ps1"
        case "psp":
            return "psp"
        default:
            return nil
        }
    }
}