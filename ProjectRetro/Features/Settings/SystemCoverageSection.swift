import SwiftUI

/// Systems and candidate emulator projects shown on About. This is coverage
/// data, not a playable emulator list.
struct SystemCoverageSection: View {
    private let entries = SystemCoverageCatalog.entries

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(entries) { entry in
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.systemName)
                        .font(.subheadline.weight(.semibold))
                    Text(entry.family)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Candidates: \(entry.candidateEmulators.joined(separator: ", "))")
                        .font(.caption)
                    Text("Status: Not bundled / not integrated")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(entry.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
    }
}