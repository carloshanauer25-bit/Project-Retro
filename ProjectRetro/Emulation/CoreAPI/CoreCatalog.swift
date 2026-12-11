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
            license: "License review required",
            requiresJIT: true,
            isBundled: false,
            notes: "A broad candidate for handheld and retro 2D libraries."
        ),
        CandidateCore(
            id: "ppsspp",
            name: "PPSSPP",
            kind: "PlayStation Portable",
            supportedSystems: ["psp"],
            license: "License review required",
            requiresJIT: true,
            isBundled: false,
            notes: "A candidate for PSP titles; performance and licensing must be checked."
        ),
        CandidateCore(
            id: "retroarch",
            name: "RetroArch",
            kind: "Core aggregator",
            supportedSystems: ["gb", "gbc", "gba", "nds", "snes", "nes", "ps1", "ps2", "psp"],
            license: "License review required",
            requiresJIT: true,
            isBundled: false,
            notes: "Aggregator entry; individual cores still need separate licensing and packaging."
        ),
        CandidateCore(
            id: "dolfinos",
            name: "DolfiNOS",
            kind: "Nintendo DS",
            supportedSystems: ["nds"],
            license: "License review required",
            requiresJIT: true,
            isBundled: false,
            notes: "A DS-focused candidate for the handheld catalog."
        ),
        CandidateCore(
            id: "provenance",
            name: "Provenance",
            kind: "Full emulator suite",
            supportedSystems: ["gb", "gbc", "gba", "nds", "snes", "nes", "ps1"],
            license: "License review required",
            requiresJIT: true,
            isBundled: false,
            notes: "An app-level candidate that would be launched through an adapter, not embedded here."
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