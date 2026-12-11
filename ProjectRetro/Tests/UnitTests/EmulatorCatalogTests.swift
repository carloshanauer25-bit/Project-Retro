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
}