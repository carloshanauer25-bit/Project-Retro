import SwiftUI

extension ThemeColor {
    var color: Color {
        let value = UInt32(hex, radix: 16) ?? 0
        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0
        return Color(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }
}

extension ThemeTokens {
    var background: Color { backgroundColor.color }
    var surface: Color { surfaceColor.color }
    var primaryText: Color { primaryTextColor.color }
    var secondaryText: Color { secondaryTextColor.color }
    var accent: Color { accentColor.color }
    var success: Color { successColor.color }
    var warning: Color { warningColor.color }
    var error: Color { errorColor.color }
}