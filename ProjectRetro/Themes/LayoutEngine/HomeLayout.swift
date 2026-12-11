import Foundation

/// Home layout structure. Layout presets control structure; themes control
/// appearance. The two are separate and can be combined.
public struct HomeLayout: Identifiable, Codable, Hashable {
    public let id: String
    public var name: String
    public var kind: LayoutKind
    public var columns: Int
    public var rows: Int
    public var spacing: Double
    public var widgetPlacements: [WidgetPlacement]
    public var iconPlacements: [IconPlacement]

    public init(
        id: String,
        name: String,
        kind: LayoutKind,
        columns: Int,
        rows: Int,
        spacing: Double = 0,
        widgetPlacements: [WidgetPlacement] = [],
        iconPlacements: [IconPlacement] = []
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.columns = columns
        self.rows = rows
        self.spacing = spacing
        self.widgetPlacements = widgetPlacements
        self.iconPlacements = iconPlacements
    }
}

public enum LayoutKind: String, Codable, CaseIterable, Sendable {
    case nintendo3DS   // 3DS-inspired icon grid, dock, widgets, folders
    case wii           // large channels, animated tiles, horizontal navigation
    case pspXMB        // horizontal categories, vertical lists
    case vita          // large tiles, game pages
    case grid          // dense launcher
    case custom        // user-defined
}

public struct WidgetPlacement: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var widgetType: String
    public var row: Int
    public var column: Int
    public var columnSpan: Int
    public var rowSpan: Int

    public init(
        id: UUID = UUID(),
        widgetType: String,
        row: Int,
        column: Int,
        columnSpan: Int = 1,
        rowSpan: Int = 1
    ) {
        self.id = id
        self.widgetType = widgetType
        self.row = row
        self.column = column
        self.columnSpan = columnSpan
        self.rowSpan = rowSpan
    }
}

public struct IconPlacement: Identifiable, Codable, Hashable {
    public let id: UUID
    public var targetID: String
    public var row: Int
    public var column: Int

    public init(
        id: UUID = UUID(),
        targetID: String,
        row: Int,
        column: Int
    ) {
        self.id = id
        self.targetID = targetID
        self.row = row
        self.column = column
    }
}