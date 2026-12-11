import Foundation

/// The JSON shape of a declarative theme manifest.
public struct ThemeManifest: Codable, Sendable {
    public let id: String
    public let name: String
    public let version: String
    public let author: String
    public let isBuiltIn: Bool
    public let cornerRadius: Double
    public let backgroundColor: String
    public let surfaceColor: String
    public let primaryTextColor: String
    public let secondaryTextColor: String
    public let accentColor: String
    public let successColor: String
    public let warningColor: String
    public let errorColor: String
}