import SwiftUI

/// What each system still needs before it can be played. This is a checklist,
/// not a claim that any emulator, core, firmware, or ROM is available.
struct PlayRequirementsSection: View {
    private let entries = PlayRequirementsCatalog.entries

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Common to every system")
                .font(.headline)

            ForEach(PlayRequirementsCatalog.commonRequirements, id: \.self) { requirement in
                Label(requirement, systemImage: "lock")
                    .font(.caption)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            Text("Per-system")
                .font(.headline)

            ForEach(entries) { entry in
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.systemName)
                        .font(.subheadline.weight(.semibold))
                    Text("Candidate: \(entry.candidateEmulator)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Still needed: \(entry.stillNeeded)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 3)
            }
        }
    }
}