import Foundation

/// Source permission/capability model from the brief.
///
/// Metadata claims are unverified until checked. Declared license and trust
/// level must be reviewed before downloading or redistributing content.
public struct SourceCapabilities: Codable, Hashable, Sendable {
    public var canReadMetadata: Bool
    public var canReadArtwork: Bool
    public var canDownload: Bool
    public var declaredLicense: String?
    public var verificationLevel: SourceTrustLevel
    public var metadataIsVerified: Bool

    public enum SourceTrustLevel: String, Codable, CaseIterable, Sendable {
        case unverified
        case communityVerified
        case publisherVerified
    }

    public init(
        canReadMetadata: Bool = false,
        canReadArtwork: Bool = false,
        canDownload: Bool = false,
        declaredLicense: String? = nil,
        verificationLevel: SourceTrustLevel = .unverified,
        metadataIsVerified: Bool = false
    ) {
        self.canReadMetadata = canReadMetadata
        self.canReadArtwork = canReadArtwork
        self.canDownload = canDownload
        self.declaredLicense = declaredLicense
        self.verificationLevel = verificationLevel
        self.metadataIsVerified = metadataIsVerified
    }
}