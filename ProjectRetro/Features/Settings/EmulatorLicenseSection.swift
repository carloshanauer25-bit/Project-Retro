import SwiftUI

/// Emulator candidates and their published licenses, shown on About.
///
/// This is a license and integration list, not a claim that any emulator or core
/// is bundled. Add a row here only after the candidate has been checked.
struct EmulatorLicenseSection: View {
    private let candidates = CoreCatalog.candidates

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Emulator candidates")
                .font(.footnote.weight(.semibold))

            ForEach(candidates) { candidate in
                VStack(alignment: .leading, spacing: 3) {
                    Text(candidate.name)
                        .font(.subheadline.weight(.semibold))
                    Text(candidate.kind)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("License: \(candidate.license)")
                        .font(.caption)
                    Text("Systems: \(candidate.supportedSystems.map(EmulatorSystemName.label).joined(separator: ", "))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Status: Not bundled / not launched")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(candidate.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Text("These entries are for attribution and integration planning. No emulator binaries, cores, or ROMs are bundled. Licenses must still be reviewed before redistribution.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private enum EmulatorSystemName {
    static func label(_ id: String) -> String {
        switch id {
        case "gb":
            return "Game Boy"
        case "gbc":
            return "Game Boy Color"
        case "gba":
            return "Game Boy Advance"
        case "nds":
            return "Nintendo DS"
        case "snes":
            return "SNES"
        case "nes":
            return "NES"
        case "ps1":
            return "PlayStation"
        case "ps2":
            return "PlayStation 2"
        case "psp":
            return "PSP"
        case "gc":
            return "GameCube"
        case "wii":
            return "Wii"
        case "n64":
            return "N64"
        case "3ds":
            return "3DS"
        case "mastersystem":
            return "Master System"
        case "gamegear":
            return "Game Gear"
        case "genesis":
            return "Genesis / Mega Drive"
        case "sega-cd":
            return "Sega CD"
        case "saturn":
            return "Saturn"
        case "dreamcast":
            return "Dreamcast"
        case "arcade":
            return "Arcade"
        case "msdos":
            return "MS-DOS / PC"
        default:
            return id.uppercased()
        }
    }
}