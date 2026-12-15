import SwiftUI

struct HelpFeedbackView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var copiedVersion = false


    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private var diagnosticsBody: String {
        let osVersion = ProcessInfo.processInfo.operatingSystemVersionString
        return """
        \n\n---
        App: SpeechNote \(appVersion)
        iOS: \(osVersion)
        """
    }

    var body: some View {
        NavigationStack {
            List {
                // MARK: - FAQ Section
                Section("Quick Help") {
                    DisclosureGroup("Microphone or dictation isn't working") {
                        Text("SpeechNote needs access to both your Microphone and Speech Recognition. Tap \"Open App Settings\" below and make sure both switches are turned on.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 4)
                    }

                    DisclosureGroup("How to change dictation language") {
                        Text("Open the top-right menu and tap \"Select Language\" to switch between supported languages such as English, Greek, French, German, and more.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 4)
                    }

                    DisclosureGroup("Punctuation & formatting tips") {
                        Text("Speak punctuation naturally while dictating—for example, say \"comma\", \"period\", \"question mark\", or \"new line\" depending on your selected language.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 4)
                    }

                    DisclosureGroup("Where are my notes stored?") {
                        Text("All notes are saved directly on your iPhone and speech is transcribed on-device. Nothing is uploaded to external servers. Use the Share button on a note to export it, and remember that deleting the app deletes your notes.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 4)
                    }
                }

                // MARK: - Permissions & Support
                Section("Support & Feedback") {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    } label: {
                        Label("Open App Settings", systemImage: "gear")
                    }

                    if let supportEmail = AppLinks.supportEmail {
                        Button {
                            sendEmail(to: supportEmail, subject: "SpeechNote Bug Report")
                        } label: {
                            Label("Report a Bug", systemImage: "ladybug")
                        }

                        Button {
                            sendEmail(to: supportEmail, subject: "SpeechNote Feature Request")
                        } label: {
                            Label("Suggest a Feature", systemImage: "lightbulb")
                        }
                    }

                    if let supportPage = AppLinks.supportPage {
                        Link(destination: supportPage) {
                            Label("Support Website", systemImage: "safari")
                        }
                    }
                }

                // MARK: - About & Legal
                Section {
                    if let privacyPolicy = AppLinks.privacyPolicy {
                        Link(destination: privacyPolicy) {
                            Label("Privacy Policy", systemImage: "hand.raised")
                        }
                    }
                } footer: {
                    VStack(spacing: 6) {
                        Button {
                            UIPasteboard.general.string = "SpeechNote \(appVersion)"
                            copiedVersion = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                copiedVersion = false
                            }
                        } label: {
                            Text(copiedVersion ? "Copied Version to Clipboard" : "SpeechNote • Version \(appVersion)")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                }
            }
            .navigationTitle("Help & Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func sendEmail(to supportEmail: String, subject: String) {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = supportEmail
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(name: "body", value: diagnosticsBody)
        ]

        if let url = components.url {
            openURL(url)
        }
    }
}

#Preview {
    HelpFeedbackView()
}
