import Foundation

/// Stable identifier for the Discover feature.
///
/// The 0.1 slice includes an in-memory JSON catalog source, unified search,
/// and a checksum-verified download manager. Site-specific adapters are Phase 4.
public enum DiscoverFeature {
    public static let identifier = "discover"
    public static let displayName = "Discover"
}