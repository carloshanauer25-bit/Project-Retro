import Foundation

/// What is still required before each system can be played.
///
/// This is a requirements/planning catalog, not a build or a legal opinion.
/// No emulator, core, firmware, key, or ROM is bundled or downloaded here.
public struct PlayRequirementEntry: Identifiable, Hashable, Sendable {
    public let id: String
    public let systemName: String
    public let candidateEmulator: String
    public let stillNeeded: String

    public init(
        id: String,
        systemName: String,
        candidateEmulator: String,
        stillNeeded: String
    ) {
        self.id = id
        self.systemName = systemName
        self.candidateEmulator = candidateEmulator
        self.stillNeeded = stillNeeded
    }
}

public enum PlayRequirementsCatalog {
    public static let commonRequirements: [String] = [
        "An emulator binary or runtime built for iOS arm64, or a verified host/document-launch path.",
        "License/redistribution review plus the required notices and attribution.",
        "Video, audio, and input bridges; frame pacing; pause/resume/reset/stop.",
        "Launch orchestration and per-game configuration passthrough for supported settings.",
        "Save files and save-state capture/restore.",
        "User-owned ROM/disc/CIA/XCI/etc. files; no firmware, keys, or ROMs are bundled.",
        "iOS build, device, and JIT/non-JIT performance/battery checks.",
        "One working console end-to-end before adding more systems."
    ]

    public static let entries: [PlayRequirementEntry] = [
        PlayRequirementEntry(
            id: "nes",
            systemName: "Nintendo Entertainment System",
            candidateEmulator: "Nestopia UE, Mesen, or FCEUmm",
            stillNeeded: "Emulator/runtime build and integration, video/audio/input, launch and config, save states, and a tested game file. No ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "snes",
            systemName: "Super Nintendo",
            candidateEmulator: "Snes9x, bsnes, or Mesen-S",
            stillNeeded: "Emulator/runtime build and integration, accuracy/audio work, launch and config, save states, and device/JIT checks. No ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "gb-gbc",
            systemName: "Game Boy / Game Boy Color",
            candidateEmulator: "SameBoy or Gambatte",
            stillNeeded: "Emulator/runtime build and integration, launch and config, save states, and game-specific compatibility checks. No ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "gba",
            systemName: "Game Boy Advance",
            candidateEmulator: "mGBA or VBA-M",
            stillNeeded: "Emulator/runtime build and integration, launch and config, save states, and input/compatibility checks. No ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "nds",
            systemName: "Nintendo DS",
            candidateEmulator: "melonDS, DeSmuME, or NooDS",
            stillNeeded: "Emulator/runtime build and integration, enhancements/multiplayer work, launch and config, save states, and BIOS handling where required. No BIOS/firmware or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "n64",
            systemName: "Nintendo 64",
            candidateEmulator: "Mupen64Plus, simple64, or parallel-n64",
            stillNeeded: "Emulator/runtime build and integration, accuracy/audio/JIT work, launch and config, save states, and device performance checks. No ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "gc-wii",
            systemName: "GameCube / Wii",
            candidateEmulator: "Dolphin / DolphiniOS",
            stillNeeded: "iOS/JIT-capable build and integration, launch and config, save states, and BIOS/Wii NAND handling where required. No BIOS/firmware or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "3ds",
            systemName: "Nintendo 3DS",
            candidateEmulator: "Azahar",
            stillNeeded: "Emulator/runtime build and integration, CIA/eShop/content handling, launch and config, save states, and firmware/keys handling if required. No firmware/keys or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "switch",
            systemName: "Nintendo Switch",
            candidateEmulator: "MeloNX (Ryujinx-based, GPLv3), Ryujinx, Sudachi, or Yuzu",
            stillNeeded: "Emulator source/build/license and project-availability review, iOS arm64 build and JIT/non-JIT test, launch/config, save states, and per-game setup. No firmware/keys or ROM is bundled. Legal/distribution review is still required before shipping."
        ),
        PlayRequirementEntry(
            id: "ps1",
            systemName: "PlayStation",
            candidateEmulator: "DuckStation, Beetle PSX, or SwanStation",
            stillNeeded: "Emulator/runtime build and integration, disc/BIOS/legal handling, launch and config, save states, and device performance checks. No BIOS/firmware or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "ps2",
            systemName: "PlayStation 2",
            candidateEmulator: "PCSX2",
            stillNeeded: "Emulator/runtime build and integration, desktop-first project iOS/toolchain verification, launch and config, save states, and BIOS/disc handling where required. No BIOS/firmware or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "psp",
            systemName: "PlayStation Portable",
            candidateEmulator: "PPSSPP",
            stillNeeded: "Emulator/runtime build and integration, JIT/non-JIT verification, launch and config, save states, and firmware handling where required. No firmware or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "mastersystem-gamegear",
            systemName: "Sega Master System / Game Gear",
            candidateEmulator: "Genesis Plus GX or Kega Fusion",
            stillNeeded: "Emulator/runtime build and integration, launch and config, save states, and license/use-term review for any non-free candidate. No ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "genesis-megadrive",
            systemName: "Sega Genesis / Mega Drive",
            candidateEmulator: "BlastEm, Genesis Plus GX, or Picodrive",
            stillNeeded: "Emulator/runtime build and integration, BIOS/license handling, launch and config, save states, and accuracy checks. No BIOS/firmware or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "sega-cd",
            systemName: "Sega CD",
            candidateEmulator: "Genesis Plus GX or Picodrive",
            stillNeeded: "Emulator/runtime build and integration, CD/ROM handling, launch and config, save states, and BIOS/license checks. No BIOS/firmware or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "saturn",
            systemName: "Sega Saturn",
            candidateEmulator: "Yabause or Mednafen",
            stillNeeded: "Emulator/runtime build and integration, complex system behavior/performance work, launch and config, save states, and BIOS/disc handling where required. No BIOS/firmware or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "dreamcast",
            systemName: "Sega Dreamcast",
            candidateEmulator: "Flycast or Redream",
            stillNeeded: "Emulator/runtime build and integration, NAND/legal handling, launch and config, save states, and license/use-term review for any non-free candidate. No BIOS/firmware/NAND or ROM is bundled."
        ),
        PlayRequirementEntry(
            id: "msdos",
            systemName: "MS-DOS / PC",
            candidateEmulator: "DOSBox-X, DOSBox Staging, or PCem",
            stillNeeded: "Emulator/runtime build and integration, DOS environment/configuration, launch and config, save states, and machine/device compatibility checks. No game files are bundled."
        ),
        PlayRequirementEntry(
            id: "arcade",
            systemName: "Arcade",
            candidateEmulator: "MAME, FinalBurn Neo, or FBNeo",
            stillNeeded: "Emulator/runtime build and integration, large MAME build/license review, launch and config, save states, and user-owned ROM/dump files. No ROM dumps or game files are bundled."
        )
    ]

    public static func entry(for id: String) -> PlayRequirementEntry? {
        entries.first { $0.id == id }
    }
}