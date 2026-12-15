import SwiftUI
import SwiftData

struct PreviewsNotesView: View {
    @Query(sort: \Note.updatedAt, order: .reverse) private var notes: [Note]
    @Environment(\.modelContext) private var modelContext
    /// Note waiting for the user to confirm deletion.
    @State private var noteToDelete: Note?

    var body: some View {
        // Remove the nested NavigationStack if it's already inside a NavigationStack in HomeScreen,
        // or keep it and make its background transparent. Here, we clear the list backgrounds:
        Group {
            List {
                if notes.isEmpty {
                    ContentUnavailableView(
                        "No Notes Yet",
                        systemImage: "note.text",
                        description: Text("Transcribe speech in the editor to create your first note.")
                    )
                    .listRowBackground(Color.clear) // Makes the empty state row transparent
                } else {
                    Section("Saved Notes") {
                        ForEach(notes) { note in
                            NavigationLink {
                                NewNoteEditorView(note: note)
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(note.content)
                                        .font(.body)
                                        .lineLimit(3)

                                    Text(note.updatedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                            .contextMenu {
                                ShareLink(item: note.content) {
                                    Label("Share", systemImage: "square.and.arrow.up")
                                }
                                Button {
                                    UIPasteboard.general.string = note.content
                                } label: {
                                    Label("Copy Text", systemImage: "doc.on.doc")
                                }
                                Divider()
                                Button(role: .destructive) {
                                    noteToDelete = note
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .leading) {
                                ShareLink(item: note.content) {
                                    Label("Share", systemImage: "square.and.arrow.up")
                                }
                                .tint(.blue)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button {
                                    noteToDelete = note
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .tint(.red)
                            }
                        }
                    }
                    .listRowBackground(Color.clear) // Makes each list cell/row transparent
                }
            }
            .scrollContentBackground(.hidden) // Hides the default list background color
            .background(.clear) // Ensures the list itself is transparent
        }
        .confirmationDialog(
            "Delete this note?",
            isPresented: Binding(
                get: { noteToDelete != nil },
                set: { if !$0 { noteToDelete = nil } }
            ),
            titleVisibility: .visible,
            presenting: noteToDelete
        ) { note in
            Button("Delete Note", role: .destructive) {
                delete(note)
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("This can't be undone.")
        }
    }

    private func delete(_ note: Note) {
        modelContext.delete(note)
        do {
            try modelContext.save()
        } catch {
            print("PreviewsNotesView: failed to delete note: \(error)")
        }
        noteToDelete = nil
    }
}

#Preview {
    PreviewsNotesView()
        .modelContainer(for: Note.self, inMemory: true)
}
