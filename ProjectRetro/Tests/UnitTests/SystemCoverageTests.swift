import Testing
@testable import ProjectRetro

@Suite("System coverage")
struct SystemCoverageTests {
    @Test("Coverage includes the requested systems and optional extras")
    func requestedSystemsArePresent() {
        let ids = Set(SystemCoverageCatalog.entries.map(\.id))
        let required = [
            "nes", "snes", "gb-gbc", "gba", "nds", "n64", "gc-wii", "3ds",
            "switch", "ps1", "ps2", "psp",
            "mastersystem-gamegear", "genesis-megadrive", "sega-cd",
            "saturn", "dreamcast", "msdos", "arcade"
        ]

        for id in required {
            #expect(ids.contains(id), "missing system coverage: \(id)")
        }
    }

    @Test("Every coverage entry has candidates and a note")
    func entriesAreCandidatesOnly() {
        #expect(SystemCoverageCatalog.entries.count == 19)
        for entry in SystemCoverageCatalog.entries {
            #expect(!entry.candidateEmulators.isEmpty)
            #expect(!entry.notes.isEmpty)
        }
    }
}