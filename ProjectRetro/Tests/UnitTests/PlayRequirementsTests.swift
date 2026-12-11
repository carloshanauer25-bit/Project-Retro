import Testing
@testable import ProjectRetro

@Suite("Play requirements")
struct PlayRequirementsTests {
    @Test("Every covered system has a play-requirements entry")
    func coverageMatchesRequirements() {
        let coverageIDs = Set(SystemCoverageCatalog.entries.map(\.id))
        let requirementIDs = Set(PlayRequirementsCatalog.entries.map(\.id))
        #expect(coverageIDs == requirementIDs)
        #expect(PlayRequirementsCatalog.entries.count == 19)
    }

    @Test("Requirements are specific and avoid claiming bundled binaries")
    func requirementsAreSpecific() {
        #expect(!PlayRequirementsCatalog.commonRequirements.isEmpty)
        for entry in PlayRequirementsCatalog.entries {
            #expect(!entry.candidateEmulator.isEmpty)
            #expect(!entry.stillNeeded.isEmpty)
            #expect(entry.stillNeeded.contains("No ") || entry.stillNeeded.contains("No firmware") || entry.stillNeeded.contains("No ROM") || entry.stillNeeded.contains("No BIOS"))
        }
    }
}