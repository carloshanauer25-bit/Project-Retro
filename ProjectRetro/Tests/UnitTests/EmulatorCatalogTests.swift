import Testing
@testable import ProjectRetro

@Suite("Emulator catalog")
struct EmulatorCatalogTests {
    @Test("Every candidate has a published license and is not bundled")
    func licensesAreRecorded() {
        #expect(!CoreCatalog.candidates.isEmpty)

        for candidate in CoreCatalog.candidates {
            #expect(!candidate.license.isEmpty)
            #expect(!candidate.license.lowercased().contains("review required"))
            #expect(!candidate.isBundled)
        }
    }

    @Test("DolphiniOS is listed for GameCube and Wii, not Dreamcast")
    func dolphinosSystems() {
        let systems = CoreCatalog.candidate(for: "dolfinos")?.supportedSystems ?? []
        #expect(systems == ["gc", "wii"])
    }

    @Test("MeloNX is recorded as the Switch candidate")
    func meloNXSwitchCandidate() {
        let candidate = CoreCatalog.candidate(for: "melonx")
        #expect(candidate != nil)
        #expect(candidate?.license.contains("GPL-3.0") == true)
        #expect(candidate?.isBundled == false)
        #expect(candidate?.supportedSystems == ["switch"])
    }

    @Test("Manic Emu is recorded as the broad-coverage candidate")
    func manicEmuCoverage() {
        let candidate = CoreCatalog.candidate(for: "manicemu")
        #expect(candidate != nil)
        #expect(candidate?.license.contains("AGPL-3.0") == true)
        #expect(candidate?.isBundled == false)
        let systems = Set(candidate?.supportedSystems ?? [])
        #expect(systems.contains("arcade"))
        #expect(systems.contains("msdos"))
        #expect(!systems.contains("switch"))
    }
}