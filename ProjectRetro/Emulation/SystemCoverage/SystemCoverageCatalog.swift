import Foundation

/// Systems this app can eventually target, with candidate emulator projects.
///
/// This is coverage/planning data only. No emulator, core, firmware, or ROM is
/// bundled, and no candidate is integrated or launched. Candidate licenses and
/// iOS build/toolchain requirements still need per-item review.
public struct SystemCoverageEntry: Identifiable, Hashable, Sendable {
    public let id: String
    public let systemName: String
    public let family: String
    public let candidateEmulators: [String]
    public let notes: String

    public init(
        id: String,
        systemName: String,
        family: String,
        candidateEmulators: [String],
        notes: String
    ) {
        self.id = id
        self.systemName = systemName
        self.family = family
        self.candidateEmulators = candidateEmulators
        self.notes = notes
    }
}

public enum SystemCoverageCatalog {
    public static let entries: [SystemCoverageEntry] = [
        SystemCoverageEntry(
            id: "nes",
            systemName: "Nintendo Entertainment System",
            family: "8-bit home console",
            candidateEmulators: ["Nestopia UE", "Mesen", "FCEUmm"],
            notes: "Core or frontend candidates; no runtime is bundled or integrated."
        ),
        SystemCoverageEntry(
            id: "snes",
            systemName: "Super Nintendo",
            family: "16-bit home console",
            candidateEmulators: ["Snes9x", "bsnes", "Mesen-S"],
            notes: "Core or frontend candidates; performance and JIT path need device checks."
        ),
        SystemCoverageEntry(
            id: "gb-gbc",
            systemName: "Game Boy / Game Boy Color",
            family: "Nintendo handheld",
            candidateEmulators: ["SameBoy", "Gambatte"],
            notes: "Core or frontend candidates; game-specific compatibility needs testing."
        ),
        SystemCoverageEntry(
            id: "gba",
            systemName: "Game Boy Advance",
            family: "Nintendo handheld",
            candidateEmulators: ["mGBA", "VBA-M"],
            notes: "Core or frontend candidates; save-state and input mapping need checks."
        ),
        SystemCoverageEntry(
            id: "nds",
            systemName: "Nintendo DS",
            family: "Nintendo handheld",
            candidateEmulators: ["melonDS", "DeSmuME", "NooDS"],
            notes: "Core or frontend candidates; DS enhancements and multiplayer need checks."
        ),
        SystemCoverageEntry(
            id: "n64",
            systemName: "Nintendo 64",
            family: "Nintendo home console",
            candidateEmulators: ["Mupen64Plus", "simple64", "parallel-n64"],
            notes: "Core or frontend candidates; accuracy, audio, and JIT need checks."
        ),
        SystemCoverageEntry(
            id: "gc-wii",
            systemName: "GameCube / Wii",
            family: "Nintendo home console",
            candidateEmulators: ["Dolphin"],
            notes: "Full-app or core candidates; Dolphin-based iOS builds need iOS/JIT review."
        ),
        SystemCoverageEntry(
            id: "3ds",
            systemName: "Nintendo 3DS",
            family: "Nintendo handheld",
            candidateEmulators: ["Azahar"],
            notes: "Full-app or core candidates; CIA/eShop content handling needs review."
        ),
        SystemCoverageEntry(
            id: "switch",
            systemName: "Nintendo Switch",
            family: "Nintendo home/handheld hybrid",
            candidateEmulators: ["MeloNX", "Ryujinx", "Sudachi", "Yuzu"],
            notes: "Legal/license/project-availability review required; MeloNX is Ryujinx-based and GPLv3; no ROMs or keys are included."
        ),
        SystemCoverageEntry(
            id: "ps1",
            systemName: "PlayStation",
            family: "Sony home console",
            candidateEmulators: ["DuckStation", "Beetle PSX", "SwanStation"],
            notes: "Core or frontend candidates; disc images and BIOS/legal handling need checks."
        ),
        SystemCoverageEntry(
            id: "ps2",
            systemName: "PlayStation 2",
            family: "Sony home console",
            candidateEmulators: ["PCSX2"],
            notes: "Full-app/core candidate; desktop-first projects need iOS/toolchain verification."
        ),
        SystemCoverageEntry(
            id: "psp",
            systemName: "PlayStation Portable",
            family: "Sony handheld",
            candidateEmulators: ["PPSSPP"],
            notes: "Full-app candidate; PSP may not require JIT for full speed on modern iPhones."
        ),
        SystemCoverageEntry(
            id: "mastersystem-gamegear",
            systemName: "Sega Master System / Game Gear",
            family: "Sega handheld/8-bit console",
            candidateEmulators: ["Genesis Plus GX", "Kega Fusion"],
            notes: "Core or frontend candidates; Kega Fusion terms need review."
        ),
        SystemCoverageEntry(
            id: "genesis-megadrive",
            systemName: "Sega Genesis / Mega Drive",
            family: "Sega 16-bit console",
            candidateEmulators: ["BlastEm", "Genesis Plus GX", "Picodrive"],
            notes: "Core or frontend candidates; BIOS/license and accuracy checks apply."
        ),
        SystemCoverageEntry(
            id: "sega-cd",
            systemName: "Sega CD",
            family: "Sega add-on",
            candidateEmulators: ["Genesis Plus GX", "Picodrive"],
            notes: "Core or frontend candidates; CD/ROM handling needs checks."
        ),
        SystemCoverageEntry(
            id: "saturn",
            systemName: "Sega Saturn",
            family: "Sega 32-bit console",
            candidateEmulators: ["Yabause", "Mednafen"],
            notes: "Full-app/core candidates; complex system behavior and performance need checks."
        ),
        SystemCoverageEntry(
            id: "dreamcast",
            systemName: "Sega Dreamcast",
            family: "Sega 128-bit console",
            candidateEmulators: ["Flycast", "Redream"],
            notes: "Full-app/core candidates; Redream terms and NAND/legal handling need review."
        ),
        SystemCoverageEntry(
            id: "msdos",
            systemName: "MS-DOS / PC",
            family: "Retro PC",
            candidateEmulators: ["DOSBox-X", "DOSBox Staging", "PCem"],
            notes: "A DOS environment is required; not a bare ROM import. iOS/build checks apply."
        ),
        SystemCoverageEntry(
            id: "arcade",
            systemName: "Arcade",
            family: "Arcade hardware",
            candidateEmulators: ["MAME", "FinalBurn Neo", "FBNeo"],
            notes: "MAME is large and build/license sensitive; no ROMs or ROM dumps are included."
        )
    ]

    public static func entry(for id: String) -> SystemCoverageEntry? {
        entries.first { $0.id == id }
    }
}