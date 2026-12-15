import Foundation

/// Public contact and legal links shown in the app.
/// Fill these in before submitting to the App Store; anything left `nil` is hidden in the UI.
enum AppLinks {
    /// Support email for bug reports and feature requests. `nil` hides the email buttons.
    /// Tip: create a dedicated free address (e.g. a new Gmail) rather than using a personal one.
    static let supportEmail: String? = "speechnote.app@gmail.com"

    /// Hosted privacy policy (see `docs/privacy.html` in the repo). Required by App Review.
    static let privacyPolicy: URL? = URL(string: "https://giorgosprm.github.io/SpeechNote/privacy.html")

    /// Hosted support page (see `docs/support.html` in the repo). Required in App Store Connect.
    static let supportPage: URL? = URL(string: "https://giorgosprm.github.io/SpeechNote/")
}
