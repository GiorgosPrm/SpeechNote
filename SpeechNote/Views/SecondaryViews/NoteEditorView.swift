import SwiftUI
import SwiftData

/// Edits a note by typing and/or dictation.
/// Pass `nil` to create a new note; it is inserted the first time it has content.
struct NoteEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @AppStorage("selectedLanguage") private var selectedLanguage: String = "en-US"

    @Binding var isTranscribing: Bool
    @State private var note: Note?
    @State private var recognizer = SpeechRecognizer()
    @State private var noteText: String
    /// Text that existed before the current dictation session; new speech is appended after it.
    @State private var textBeforeDictation = ""

    init(note: Note? = nil, isTranscribing: Binding<Bool>) {
        _note = State(initialValue: note)
        _noteText = State(initialValue: note?.content ?? "")
        _isTranscribing = isTranscribing
    }

    var body: some View {
        VStack(spacing: 20) {
            TextEditor(text: $noteText)
                .padding()
                .border(Color.gray.opacity(0.3), width: 1)
                .frame(maxHeight: .infinity)
                // Typing while dictating would be overwritten by the live transcript.
                .disabled(recognizer.state != .idle)

            statusView

            Button {
                Task { await toggleTranscription() }
            } label: {
                VStack {
                    Image(systemName: isTranscribing ? "stop.circle.fill" : "mic.circle.fill")
                        .font(.title)
                    Text(isTranscribing ? "Stop" : "Start Recording")
                        .bold()
                }
                .foregroundColor(.white)
                .padding()
                .background(isTranscribing ? Color.red : Color.blue)
                .cornerRadius(20)
            }
            .disabled(recognizer.state == .preparing || recognizer.state == .stopping)
            .accessibilityLabel(isTranscribing ? "Stop recording" : "Start recording")
        }
        .padding()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    ShareLink(item: noteText) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        UIPasteboard.general.string = noteText
                    } label: {
                        Label("Copy Text", systemImage: "doc.on.doc")
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(noteText.isEmptyOrWhiteSpace || recognizer.state != .idle)
                .accessibilityLabel("Share note")
            }
        }
        .onChange(of: recognizer.transcript) { _, newTranscript in
            guard recognizer.state != .idle else { return }
            noteText = Self.join(textBeforeDictation, newTranscript)
        }
        .onChange(of: recognizer.state) { _, newState in
            isTranscribing = newState == .recording
        }
        .onChange(of: selectedLanguage) { _, newLanguage in
            guard recognizer.isRecording else { return }
            // Commit what was said so far, then continue in the new language.
            Task {
                await recognizer.stop()
                textBeforeDictation = noteText
                await recognizer.start(languageCode: newLanguage)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                Task { await stopAndSave() }
            }
        }
        .onDisappear {
            Task { await stopAndSave() }
        }
    }

    @ViewBuilder
    private var statusView: some View {
        switch recognizer.state {
        case .preparing:
            ProgressView("Preparing…")
                .font(.caption)
        case .recording:
            Label("Listening…", systemImage: "waveform")
                .font(.caption)
                .foregroundStyle(.secondary)
                .symbolEffect(.variableColor.iterative)
        case .idle, .stopping:
            if let error = recognizer.errorMessage {
                VStack(spacing: 6) {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                    if recognizer.permissionDenied {
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                openURL(url)
                            }
                        }
                        .font(.caption.bold())
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private func toggleTranscription() async {
        if recognizer.state == .idle {
            textBeforeDictation = noteText
            await recognizer.start(languageCode: selectedLanguage)
        } else {
            await stopAndSave()
        }
    }

    private func stopAndSave() async {
        if recognizer.state != .idle {
            await recognizer.stop()
            noteText = Self.join(textBeforeDictation, recognizer.transcript)
        }
        save()
    }

    /// Inserts a new note or updates the existing one. Empty new notes are not saved.
    private func save() {
        let trimmed = noteText.trimmingCharacters(in: .whitespacesAndNewlines)
        if let note {
            guard note.content != noteText else { return }
            note.content = noteText
            note.updatedAt = .now
        } else {
            guard !trimmed.isEmpty else { return }
            let newNote = Note(content: noteText)
            modelContext.insert(newNote)
            note = newNote
        }

        do {
            try modelContext.save()
        } catch {
            print("NoteEditorView: failed to save note: \(error)")
        }
    }

    /// Appends dictated text to existing text with a single separating space.
    private static func join(_ existing: String, _ dictated: String) -> String {
        let dictated = dictated.trimmingCharacters(in: .whitespaces)
        guard !dictated.isEmpty else { return existing }
        guard !existing.isEmpty else { return dictated }
        let separator = existing.last?.isWhitespace == true ? "" : " "
        return existing + separator + dictated
    }
}

#Preview {
    NoteEditorView(isTranscribing: .constant(false))
        .modelContainer(for: Note.self, inMemory: true)
}
