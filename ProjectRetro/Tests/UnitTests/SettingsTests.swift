import Testing
@testable import ProjectRetro

@Suite("Settings")
struct SettingsTests {
    @Test("Settings round-trip through JSON")
    func jsonRoundTrip() throws {
        let settings = AppSettings(
            selectedLayoutID: "grid",
            selectedThemeID: "paper",
            seededDemoData: true
        )
        let data = try JSONEncoder().encode(settings)
        let decoded = try JSONDecoder().decode(AppSettings.self, from: data)
        #expect(decoded.selectedLayoutID == settings.selectedLayoutID)
        #expect(decoded.selectedThemeID == settings.selectedThemeID)
        #expect(decoded.seededDemoData == settings.seededDemoData)
    }
}