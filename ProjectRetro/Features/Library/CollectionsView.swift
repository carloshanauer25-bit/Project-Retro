import SwiftUI

struct CollectionsView: View {
    let container: AppContainer
    let onDone: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var collections: [GameCollection] = []
    @State private var newName = ""
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            List {
                Section("Collections") {
                    if collections.isEmpty {
                        Text("No collections yet. Create one to group games.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(collections) { collection in
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(collection.name)
                                        .font(.headline)
                                    Text("\(container.libraryStore.games(in: collection.id).count) games")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button(role: .destructive) {
                                    remove(collection)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                    }
                }

                Section("New collection") {
                    TextField("Name", text: $newName)
                    Button("Create") {
                        create()
                    }
                }
            }
            .navigationTitle("Collections")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        onDone()
                        dismiss()
                    }
                }
            }
            .onAppear(perform: refresh)
            .alert("Collections", isPresented: alertBinding) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private func refresh() {
        collections = container.libraryStore.collections()
    }

    private func create() {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            alertMessage = "Give the collection a name."
            return
        }
        do {
            try container.libraryStore.addCollection(name: trimmed)
            newName = ""
            refresh()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private func remove(_ collection: GameCollection) {
        do {
            try container.libraryStore.removeCollection(id: collection.id)
            refresh()
        } catch {
            alertMessage = error.localizedDescription
        }
    }
}