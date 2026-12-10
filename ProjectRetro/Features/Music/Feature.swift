import Foundation

/// Stable identifier for the Music feature.
///
/// Views, navigation, and interaction design are intentionally not implemented:
/// frontend work is governed by the pending `skill.md`. The music player is not
/// implemented; `Track`/`Playlist` models only.
public enum MusicFeature {
    public static let identifier = "music"
    public static let displayName = "Music"
}