import Foundation

/// Stable identifier for the Widgets feature.
///
/// Views, navigation, and interaction design are intentionally not implemented:
/// frontend work is governed by the pending `skill.md`. Widgets are in-app
/// (not WidgetKit); no widget framework is implemented yet.
public enum WidgetsFeature {
    public static let identifier = "widgets"
    public static let displayName = "Widgets"
}