import Testing
@testable import ProjectRetro

@Suite("Layout presets")
struct LayoutCatalogTests {
    @Test("3DS and Grid presets resolve by id")
    func presetResolution() {
        #expect(LayoutCatalog.all.count == 2)
        #expect(LayoutCatalog.layout(id: "nintendo3ds").columns == 4)
        #expect(LayoutCatalog.layout(id: "grid").columns == 6)
        #expect(LayoutCatalog.layout(id: "missing").id == "nintendo3ds")
    }
}