import SwiftUI

struct WidgetEditorView: View {
    @Binding var placements: [WidgetPlacement]
    let tokens: ThemeTokens
    let onDone: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Current widgets") {
                    if placements.isEmpty {
                        Text("No widgets yet. Add one to start.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(Array(placements.enumerated()), id: \.element.id) { index, placement in
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(kind(for: placement).title)
                                        .font(.headline)
                                    Text("Row \(placement.row + 1), column \(placement.column + 1)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button {
                                    remove(at: index)
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundStyle(tokens.error)
                                }
                                .buttonStyle(.borderless)
                            }
                            HStack {
                                Button {
                                    move(at: index, by: -1)
                                } label: {
                                    Image(systemName: "arrow.up.left")
                                }
                                .buttonStyle(.borderless)
                                .disabled(index == 0)

                                Button {
                                    move(at: index, by: 1)
                                } label: {
                                    Image(systemName: "arrow.down.right")
                                }
                                .buttonStyle(.borderless)
                                .disabled(index == placements.count - 1)

                                Spacer()
                            }
                        }
                    }
                }

                Section("Add") {
                    Menu("Add widget") {
                        ForEach(WidgetKind.allCases, id: \.self) { kind in
                            Button(kind.title) {
                                add(kind)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Widgets")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        onDone()
                        dismiss()
                    }
                }
            }
        }
    }

    private func kind(for placement: WidgetPlacement) -> WidgetKind {
        WidgetKind(rawValue: placement.widgetType) ?? .clock
    }

    private func add(_ kind: WidgetKind) {
        placements.append(
            WidgetPlacement(
                widgetType: kind.rawValue,
                row: placements.count,
                column: 0
            )
        )
    }

    private func move(at index: Int, by offset: Int) {
        let target = index + offset
        guard placements.indices.contains(target) else { return }
        placements.swapAt(index, target)
        renumber()
    }

    private func remove(at index: Int) {
        guard placements.indices.contains(index) else { return }
        placements.remove(at: index)
        renumber()
    }

    private func renumber() {
        for index in placements.indices {
            placements[index].row = index
            placements[index].column = 0
        }
    }
}