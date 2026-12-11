import Testing
@testable import ProjectRetro

@Suite("Companion emulator handoff")
struct CompanionEmulatorTests {
    @Test("Manic Emu is broad but still not a Switch candidate")
    func manicCoverage() {
        let systems = Set(CompanionEmulator.manicEmu.supportedSystems)
        #expect(systems.contains("arcade"))
        #expect(systems.contains("msdos"))
        #expect(!systems.contains("switch"))
    }

    @Test("Companion adapters use document handoff, not direct launch")
    func capabilities() async {
        let manic = CompanionEmulator.manicEmu
        #expect(manic.requiresJIT)
        let capabilities = await manic.capabilities()
        #expect(capabilities.supportsDocumentHandoff)
        #expect(!capabilities.supportsDirectLaunch)
        #expect(capabilities.supportsManualLaunch)
        #expect(capabilities.requiresJIT)
    }

    @Test("MeloNX is a Switch-only companion candidate")
    func meloNXScope() {
        #expect(CompanionEmulator.meloNX.supportedSystems == ["switch"])
        #expect(CompanionEmulator.meloNX.requiresJIT)
    }
}