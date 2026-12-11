import SwiftUI

struct NewPlaylistView: View {
    let container: AppContainer
    let onCreated: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Playlist name") {
                    TextField("Name", text: $name)
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle("New playlist")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { save() }
                }
            }
            .alert("Playlist", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            alertMessage = "Give the playlist a name."
            return
        }
        do {
            try container.musicStore.addPlaylist(Playlist(name: trimmed))
            onCreated()
            dismiss()
        } catch {
            alertMessage = error.localizedDescription
        }
    }
}