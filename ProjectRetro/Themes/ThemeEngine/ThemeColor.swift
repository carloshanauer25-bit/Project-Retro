import Foundation

/// A color stored as a normalized six-digit hex string.
public struct ThemeColor: Codable, Hashable, Sendable {
    public let hex: String

    public init(hex: String) {
        let cleaned = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        self.hex = cleaned.uppercased()
    }
}