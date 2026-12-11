import SwiftUI

struct NewGameView: View {
    let container: AppContainer
    let onCreated: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var systemID = SystemCatalog.all.first?.id ?? "snes"
    @State private var summary = ""
    @State private var region = ""
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Game") {
                    TextField("Title", text: $title)
                    Picker("System", selection: $systemID) {
                        ForEach(SystemCatalog.all, id: \.id) { system in
                            Text(system.name).tag(system.id)
                        }
                    }
                    TextField("Summary", text: $summary, axis: .vertical)
                        .lineLimit(3...6)
                    TextField("Region", text: $region)
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle("New game")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        save()
                    }
                }
            }
            .alert("Game", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            alertMessage = "Give the game a title."
            return
        }
        do {
            _ = try container.libraryStore.addManualGame(
                title: trimmedTitle,
                systemID: systemID,
                summary: summary,
                region: region
            )
            onCreated()
            dismiss()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }
}