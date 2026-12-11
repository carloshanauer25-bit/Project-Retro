import Foundation

/// Concrete color roles for a theme. One background, one accent, and semantic
/// states only. No decorative gradients are represented.
public struct ThemeTokens: Codable, Hashable, Sendable {
    public var backgroundColor: ThemeColor
    public var surfaceColor: ThemeColor
    public var primaryTextColor: ThemeColor
    public var secondaryTextColor: ThemeColor
    public var accentColor: ThemeColor
    public var successColor: ThemeColor
    public var warningColor: ThemeColor
    public var errorColor: ThemeColor

    public init(
        backgroundColor: ThemeColor,
        surfaceColor: ThemeColor,
        primaryTextColor: ThemeColor,
        secondaryTextColor: ThemeColor,
        accentColor: ThemeColor,
        successColor: ThemeColor,
        warningColor: ThemeColor,
        errorColor: ThemeColor
    ) {
        self.backgroundColor = backgroundColor
        self.surfaceColor = surfaceColor
        self.primaryTextColor = primaryTextColor
        self.secondaryTextColor = secondaryTextColor
        self.accentColor = accentColor
        self.successColor = successColor
        self.warningColor = warningColor
        self.errorColor = errorColor
    }

    public static let fallback = ThemeTokens(
        backgroundColor: ThemeColor(hex: "#0B0D12"),
        surfaceColor: ThemeColor(hex: "#151922"),
        primaryTextColor: ThemeColor(hex: "#F2F5F7"),
        secondaryTextColor: ThemeColor(hex: "#9AA4B2"),
        accentColor: ThemeColor(hex: "#5AC8FA"),
        successColor: ThemeColor(hex: "#3DDC97"),
        warningColor: ThemeColor(hex: "#FFC24B"),
        errorColor: ThemeColor(hex: "#FF6B6B")
    )
}