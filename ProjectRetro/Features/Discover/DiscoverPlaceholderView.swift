import SwiftUI

/// Legacy scaffold placeholder retained for the 0.1 file contract.
///
/// This view is not presented by `RootView`; the implemented discovery UI is
/// `DiscoverView.swift` on the Discover tab.
struct DiscoverPlaceholderView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 40))
                    .foregroundStyle(.secondary)
                Text("Discover")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("The JSON catalog search, source manager, and download flow are on the Discover tab.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            .padding(32)
            .navigationTitle("Discover")
        }
    }
}