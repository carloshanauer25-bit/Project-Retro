import Foundation

/// Stable identifier for the Widgets feature.
///
/// Views, navigation, and interaction design follow `design.md`. Widgets are
/// in-app (not WidgetKit); the 0.1 slice includes thirteen widget kinds, a
/// layout default, and an add/remove/reorder editor persisted in settings.
public enum WidgetsFeature {
    public static let identifier = "widgets"
    public static let displayName = "Widgets"
}