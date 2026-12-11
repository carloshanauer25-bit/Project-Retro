import SwiftUI

/// Legacy scaffold placeholder retained for the 0.1 file contract.
///
/// This view is not presented by `RootView`; the implemented music UI is
/// `MusicView.swift` on the Music tab.
struct MusicPlaceholderView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "music.note")
                    .font(.system(size: 40))
                    .foregroundStyle(.secondary)
                Text("Music")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("The local player, playlists, and import controls are on the Music tab.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            .padding(32)
            .navigationTitle("Music")
        }
    }
}