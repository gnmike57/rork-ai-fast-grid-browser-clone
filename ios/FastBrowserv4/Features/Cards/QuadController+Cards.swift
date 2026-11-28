import Foundation
import WebKit
import os

/// Card autofill across the grid.
///
/// The window order used here is exactly the mirroring order — enabled
/// windows, leader first — so "window one gets the first card" means the same
/// thing in the wallet's window map, in a toolbar fill, and in a Follow the
/// Leader substitution. Deriving all three from one order is what stops the
/// map from quietly lying about where a card will land.
extension QuadController {

    private static let cardLog = Logger(subsystem: "com.fastfill.browser", category: "Cards")

    /// Enabled windows in assignment order. Disabled cells (the 3×3 centre in
    /// dual-site) are absent, so they never consume a card.
    var cardWindowOrder: [QuadSession] { enabledSessions }

    /// The card a specific window will fill, if any.
    func assignedCard(for session: QuadSession) -> CardRecord? {
        guard let position = cardWindowOrder.firstIndex(where: { $0.index == session.index }) else { return nil }
        return CardVault.shared.record(forPosition: position)
    }

    func assignedCardPayload(for session: QuadSession) -> CardFillPayload? {
        guard let record = assignedCard(for: session) else { return nil }
        return CardVault.shared.payload(for: record)
    }

    // MARK: - Filling

    /// Fills every live window with its assigned card.
    ///
    /// - Returns: how many windows were reached and how many card fields the
    ///   pages exposed between them. Both numbers are reported to the user:
    ///   a checkout with nothing to fill has to look different from a
    ///   successful fill, or the button feels broken on the pages where it
    ///   matters most.
    @discardableResult
    func fillCardsInAllWindows() async -> CardFillSummary {
        let targets = cardWindowOrder
        guard !targets.isEmpty else { return CardFillSummary() }
        guard !CardVault.shared.isEmpty else {
            return CardFillSummary(missingCards: targets.count)
        }
        var summary = CardFillSummary()
        // Every window fills at once rather than in turn: a sixteen-window
        // grid filled serially would leave the last tile waiting out fifteen
        // page round-trips. Each fill is already bounded by its own timeout,
        // so one wedged web process can't hold up the rest. Each window's
        // fill is registered under its own key, so it supersedes a pending
        // auto-fill there and is cancelled if the app locks.
        var running: [Task<CardFillOutcome, Never>] = []
        for session in targets {
            guard let payload = assignedCardPayload(for: session) else {
                summary.missingCards += 1
                continue
            }
            running.append(startManualFill(in: session, payload: payload))
        }
        for task in running {
            summary.record(await task.value)
        }
        return summary
    }

    /// Fills one window with its assigned card.
    @discardableResult
    func fillCard(in session: QuadSession) async -> CardFillOutcome {
        guard let payload = assignedCardPayload(for: session) else {
            return CardFillOutcome(reason: "no-card")
        }
        return await startManualFill(in: session, payload: payload).value
    }

    static func cardFillKey(for session: QuadSession) -> String {
        "quad-\(session.index)"
    }

    /// A user-requested fill: bound to whatever origin the window shows right
    /// now. If armed auto-fill is on and the page had card fields, its site
    /// becomes approved for later automatic fills.
    private func startManualFill(in session: QuadSession, payload: CardFillPayload) -> Task<CardFillOutcome, Never> {
        let index = session.index
        return CardFillTasks.shared.run(
            Self.cardFillKey(for: session),
            fallback: CardFillOutcome(reason: "not-allowed")
        ) { [weak self] in
            guard let self,
                  let target = self.sessions.first(where: { $0.index == index }),
                  let webView = target.webView else {
                return CardFillOutcome(reason: "no-webview")
            }
            let url = webView.url
            guard let origin = SessionTransferService.normalizedOrigin(url) else {
                return CardFillOutcome(reason: "not-allowed")
            }
            let outcome = await self.fillCard(in: target, webView: webView, origin: origin, payload: payload)
            if outcome.didFindFields, CardVault.shared.isAutoFillArmed {
                CardVault.shared.approveAutoFillSites(for: [url])
            }
            return outcome
        }
    }

    /// Runs the injected fill inside one specific web view, bound to
    /// `origin`, with a hard timeout so a wedged web process can never hang
    /// the whole grid's fill.
    private func fillCard(
        in session: QuadSession,
        webView: WKWebView,
        origin: String,
        payload: CardFillPayload
    ) async -> CardFillOutcome {
        // The window may have been recycled onto a new web view meanwhile.
        guard session.webView === webView else { return CardFillOutcome(reason: "superseded") }
        let outcome = await CardFillService.fill(
            payload,
            in: webView,
            expectedOrigin: origin,
            timeout: activeSpeedProfile.followLeaderActionTimeout.seconds
        )
        if outcome.filled > 0 || outcome.isVerifiedComplete {
            session.cardLast4 = payload.record.last4
            session.cardFillPulse &+= 1
        }
        return outcome
    }

    // MARK: - Auto-fill on checkout

    /// Called when a window finishes loading. With auto-fill armed this fills
    /// the window's card if — and only if — the page is on an approved HTTPS
    /// site and actually exposes card fields.
    ///
    /// The fill is bound to the web view and origin that finished loading:
    /// if the window navigates, is recycled, or a newer fill starts before
    /// the settle delay ends, this one is dropped rather than retargeted.
    func autoFillCardIfArmed(session s: QuadSession) {
        let vault = CardVault.shared
        guard !s.isDisabled, let webView = s.webView,
              vault.isAutoFillAllowed(for: webView.url), !vault.isEmpty,
              let origin = SessionTransferService.normalizedOrigin(webView.url) else { return }
        let index = s.index
        CardFillTasks.shared.run(
            Self.cardFillKey(for: s),
            fallback: ()
        ) { [weak self, weak webView] in
            // A short settle: card frames on a real checkout mount after the
            // document itself reports done.
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled, let self, let webView,
                  let session = self.sessions.first(where: { $0.index == index }),
                  session.webView === webView, !session.isLoading,
                  CardVault.shared.isAutoFillAllowed(for: webView.url),
                  SessionTransferService.normalizedOrigin(webView.url) == origin,
                  let payload = self.assignedCardPayload(for: session) else { return }
            let outcome = await self.fillCard(in: session, webView: webView, origin: origin, payload: payload)
            if outcome.didFindFields {
                Self.cardLog.info("auto-filled \(session.id, privacy: .public) found=\(outcome.found) verified=\(outcome.verified ?? -1)")
            }
        }
    }

    // MARK: - Follow the Leader substitution

    /// Rewrites a mirrored action so a rotate-mode follower types its own card
    /// rather than the leader's.
    ///
    /// In same-as-leader mode this is a pass-through: every window is meant to
    /// end up with identical details, and the leader's own keystrokes already
    /// say what those are.
    func cardSubstitutedAction(
        _ action: FollowLeaderAction,
        for follower: QuadSession
    ) -> FollowLeaderAction {
        guard CardVault.shared.mode == .rotate,
              action.kind == .input || action.kind == .select,
              CardFieldKind.classify(hint: action.hint) != nil,
              let payload = assignedCardPayload(for: follower) else { return action }
        let substituted = CardSubstitution.substitute(action, with: payload)
        if substituted.value != action.value {
            follower.cardLast4 = payload.record.last4
        }
        return substituted
    }
}

/// Totals for one card fill across one or more windows.
nonisolated struct CardFillSummary: Equatable, Sendable {
    /// Windows whose page the fill script actually ran in (or may still be
    /// running in, for timeouts).
    var windows: Int = 0
    /// Windows whose page exposed card fields.
    var windowsWithFields: Int = 0
    /// Card fields seen across every window.
    var found: Int = 0
    /// Fields actually written.
    var filled: Int = 0
    /// Windows skipped because no card could be resolved for them.
    var missingCards: Int = 0
    /// Windows with card fields where read-back could not confirm every
    /// field holds the card (page rejected, reformatted or moved on).
    var unconfirmedWindows: Int = 0
    /// Windows where native waiting timed out; the page may still fill.
    var timedOutWindows: Int = 0
    /// Windows never written to: page changed, fill superseded or cancelled,
    /// app locked, or the window was gone.
    var skippedWindows: Int = 0

    mutating func record(_ outcome: CardFillOutcome) {
        if outcome.reason == "no-card" { missingCards += 1; return }
        if outcome.wasSkipped || outcome.wasCancelled { skippedWindows += 1; return }
        windows += 1
        if outcome.timedOut { timedOutWindows += 1; return }
        found += outcome.found
        filled += outcome.filled
        if outcome.didFindFields {
            windowsWithFields += 1
            if !outcome.isVerifiedComplete { unconfirmedWindows += 1 }
        }
    }

    /// The message shown after a fill. A page with no card fields has to read
    /// differently from a successful fill, and a fill the page did not accept
    /// has to read differently again — claiming success there is worse than
    /// silence.
    var toastMessage: String {
        if windows == 0 {
            if missingCards > 0 { return "No card saved yet" }
            if skippedWindows > 0 { return "Nothing filled — the page changed or isn’t a web page" }
            return "No windows to fill"
        }
        if windowsWithFields == 0 {
            if timedOutWindows > 0 {
                return "Page is slow to respond — check the card fields"
            }
            return "No card fields on this page"
        }
        let windowWord = windowsWithFields == 1 ? "window" : "windows"
        let fieldWord = found == 1 ? "field" : "fields"
        var message: String
        if unconfirmedWindows >= windowsWithFields {
            message = "Found \(found) card \(fieldWord) in \(windowsWithFields) \(windowWord) — check them"
        } else {
            message = "Filled \(windowsWithFields) \(windowWord) · \(found) card \(fieldWord)"
            if unconfirmedWindows > 0 { message += " · check \(unconfirmedWindows)" }
        }
        if timedOutWindows > 0 { message += " · \(timedOutWindows) slow" }
        let notReached = skippedWindows + missingCards
        if notReached > 0 { message += " · \(notReached) skipped" }
        return message
    }
}
