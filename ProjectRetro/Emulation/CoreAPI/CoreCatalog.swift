import Foundation

/// Candidate emulator/core registry entries. No binaries or runtimes are
/// bundled: this is the discovery surface that a signed build can later fill.
public struct CandidateCore: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let kind: String
    public let supportedSystems: [String]
    public let license: String
    public let requiresJIT: Bool
    public let isBundled: Bool
    public let notes: String

    public init(
        id: String,
        name: String,
        kind: String,
        supportedSystems: [String],
        license: String,
        requiresJIT: Bool,
        isBundled: Bool,
        notes: String
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.supportedSystems = supportedSystems
        self.license = license
        self.requiresJIT = requiresJIT
        self.isBundled = isBundled
        self.notes = notes
    }
}

public enum CoreCatalog {
    public static let candidates: [CandidateCore] = [
        CandidateCore(
            id: "delta",
            name: "Delta",
            kind: "Multi-system emulator",
            supportedSystems: ["gb", "gbc", "gba", "nds", "snes", "nes"],
            license: "AGPL-3.0",
            requiresJIT: true,
            isBundled: false,
            notes: "Full-emulator app with its own cores and dependencies; original-code permission and App Store conditions must be honored. A candidate for handheld and retro 2D libraries."
        ),
        CandidateCore(
            id: "ppsspp",
            name: "PPSSPP",
            kind: "PlayStation Portable",
            supportedSystems: ["psp"],
            license: "GPL-2.0-or-later",
            requiresJIT: true,
            isBundled: false,
            notes: "Full-emulator app. PSP may not require JIT for full speed on modern iPhones; verify before relying on it."
        ),
        CandidateCore(
            id: "retroarch",
            name: "RetroArch",
            kind: "Core aggregator",
            supportedSystems: ["gb", "gbc", "gba", "nds", "snes", "nes", "ps1", "ps2", "psp"],
            license: "GPL-3.0 frontend; cores vary",
            requiresJIT: true,
            isBundled: false,
            notes: "Frontend plus individual libretro cores; each core has its own license, build, and redistribution terms. Some cores are non-commercial or restricted; do not assume all are usable."
        ),
        CandidateCore(
            id: "dolfinos",
            name: "DolphiniOS",
            kind: "GameCube / Wii",
            supportedSystems: ["gc", "wii"],
            license: "GPL-2.0-or-later / GPLv3-compatible aggregate",
            requiresJIT: true,
            isBundled: false,
            notes: "Full-emulator app based on Dolphin. The earlier candidate list said DolfiNOS and Dreamcast; the iOS project is DolphiniOS for GameCube/Wii. Verify iOS 26, JIT, and redistribution terms."
        ),
        CandidateCore(
            id: "provenance",
            name: "Provenance",
            kind: "Full emulator suite",
            supportedSystems: ["gb", "gbc", "gba", "nds", "snes", "nes", "ps1"],
            license: "BSD-3-Clause app; bundled cores vary",
            requiresJIT: true,
            isBundled: false,
            notes: "Full-app frontend that would be launched through an adapter, not embedded here. It bundles many cores under GPL, LGPL, MIT/BSD, and other licenses; check each core's own terms."
        )
    ]

    public static func registeredCores() -> [EmulatorCore] {
        candidates.map { candidate in
            EmulatorCore(
                id: candidate.id,
                name: candidate.name,
                version: "candidate",
                supportedSystems: candidate.supportedSystems,
                license: candidate.license,
                capabilities: EmulatorCapabilities(
                    requiresJIT: candidate.requiresJIT,
                    isEmbedded: candidate.isBundled
                )
            )
        }
    }

    public static func candidate(for id: String) -> CandidateCore? {
        candidates.first { $0.id == id }
    }
}