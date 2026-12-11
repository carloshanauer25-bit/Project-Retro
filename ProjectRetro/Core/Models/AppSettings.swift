import Foundation

/// App-level settings persisted as JSON. Layout and theme selection are IDs;
/// the catalogs own the concrete values. Widget placements and configured
/// sources are included so the home menu and discovery tabs survive relaunch.
public struct AppSettings: Codable, Sendable {
    public var selectedLayoutID: String
    public var selectedThemeID: String
    public var seededDemoData: Bool
    public var widgetPlacements: [WidgetPlacement]
    public var sources: [Source]

    public init(
        selectedLayoutID: String = "nintendo3ds",
        selectedThemeID: String = "midnight",
        seededDemoData: Bool = false,
        widgetPlacements: [WidgetPlacement] = [],
        sources: [Source] = []
    ) {
        self.selectedLayoutID = selectedLayoutID
        self.selectedThemeID = selectedThemeID
        self.seededDemoData = seededDemoData
        self.widgetPlacements = widgetPlacements
        self.sources = sources
    }

    private enum CodingKeys: String, CodingKey {
        case selectedLayoutID
        case selectedThemeID
        case seededDemoData
        case widgetPlacements
        case sources
    }

    /// Decode missing keys with the 0.1 defaults. This keeps settings.json
    /// files written before widget/source configuration readable.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        selectedLayoutID = try container.decodeIfPresent(String.self, forKey: .selectedLayoutID) ?? "nintendo3ds"
        selectedThemeID = try container.decodeIfPresent(String.self, forKey: .selectedThemeID) ?? "midnight"
        seededDemoData = try container.decodeIfPresent(Bool.self, forKey: .seededDemoData) ?? false
        widgetPlacements = try container.decodeIfPresent([WidgetPlacement].self, forKey: .widgetPlacements) ?? []
        sources = try container.decodeIfPresent([Source].self, forKey: .sources) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(selectedLayoutID, forKey: .selectedLayoutID)
        try container.encode(selectedThemeID, forKey: .selectedThemeID)
        try container.encode(seededDemoData, forKey: .seededDemoData)
        try container.encode(widgetPlacements, forKey: .widgetPlacements)
        try container.encode(sources, forKey: .sources)
    }
}