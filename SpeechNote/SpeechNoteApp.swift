import SwiftData
import SwiftUI

@main
struct SpeechNoteApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeScreen()
            }
            .modelContainer(for: Note.self)
        }
    }
}
