import SwiftUI

struct GameEditView: View {
    let container: AppContainer
    let game: Game

    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var systemID: String
    @State private var summary: String
    @State private var region: String
    @State private var alertMessage: String?

    init(container: AppContainer, game: Game) {
        self.container = container
        self.game = game
        _title = State(initialValue: game.title)
        _systemID = State(initialValue: game.systemID)
        _summary = State(initialValue: game.summary ?? "")
        _region = State(initialValue: game.region ?? "")
    }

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
            .navigationTitle("Edit game")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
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
        var updated = game
        updated.title = trimmedTitle
        updated.systemID = systemID
        updated.summary = summary.isEmpty ? nil : summary
        updated.region = region.isEmpty ? nil : region
        updated.updatedAt = Date()
        do {
            try container.libraryStore.updateGame(updated)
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