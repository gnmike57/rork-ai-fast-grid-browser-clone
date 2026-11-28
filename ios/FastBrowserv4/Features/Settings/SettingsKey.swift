import Foundation

/// Shared `UserDefaults` keys for settings read from more than one place
/// (a settings screen's `@AppStorage` plus a service reading it directly).
/// Defined once so a typo in a copy-pasted string literal can't silently
/// desync a reader from the writer.
nonisolated enum SettingsKey {
    static let autoFillOnPageLoad = "autoFillOnPageLoad"
    static let offerToSavePasswords = "offerToSavePasswords"
    /// Fresh opt-in after correcting the previous no-sensitive-content claim.
    /// Do not migrate the old screenshot consent into this key.
    static let aiScreenshotConsent = "aiScreenshotConsent.v2"
    /// `SessionCloneLoadTiming.rawValue` — whether cloned windows wait for
    /// their session before loading or load first and refresh after.
    static let sessionCloneLoadTiming = "sessionCloneLoadTiming"
    /// Seconds (1.0...10.0) to wait after a site's login response settles and
    /// its screenshot is captured before rotating to the next login attempt.
    static let rcrPostResponseDelay = "rcrPostResponseDelay"
    static let minPostResponseDelay: Double = 1.0
    static let maxPostResponseDelay: Double = 10.0
    static let defaultPostResponseDelay: Double = 2.0

    static func clampedPostResponseDelay(_ raw: Double) -> Double {
        let clamped = min(max(raw, minPostResponseDelay), maxPostResponseDelay)
        return (clamped * 2).rounded() / 2
    }

    static var currentPostResponseDelay: Double {
        if UserDefaults.standard.object(forKey: rcrPostResponseDelay) == nil {
            return defaultPostResponseDelay
        }
        let stored = UserDefaults.standard.double(forKey: rcrPostResponseDelay)
        return clampedPostResponseDelay(stored)
    }
}
