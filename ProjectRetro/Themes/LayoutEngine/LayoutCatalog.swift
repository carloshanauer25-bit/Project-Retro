import Foundation

/// Home structure presets. Themes and layouts are separate choices.
public enum LayoutCatalog {
    public static let all: [HomeLayout] = [
        HomeLayout(
            id: "nintendo3ds",
            name: "3DS",
            kind: .nintendo3DS,
            columns: 4,
            rows: 5,
            spacing: 16,
            widgetPlacements: [
                WidgetPlacement(widgetType: "clock", row: 0, column: 0),
                WidgetPlacement(widgetType: "playtime", row: 0, column: 1),
                WidgetPlacement(widgetType: "libraryStats", row: 0, column: 2)
            ]
        ),
        HomeLayout(id: "grid", name: "Grid", kind: .grid, columns: 6, rows: 6, spacing: 8)
    ]

    public static func layout(id: String) -> HomeLayout {
        all.first { $0.id == id } ?? all[0]
    }
}