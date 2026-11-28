import Foundation
import WebKit

/// Runs the injected card fill inside one web view.
///
/// Shared by multi-window mode and single-window mode so both take the exact
/// same path — a card that fills on a grid tile must behave identically in a
/// single window, or the feature is two features.
@MainActor
enum CardFillService {

    /// - Parameter expectedOrigin: the normalized origin the caller verified.
    ///   The page script re-checks it before writing, so a document that
    ///   changed in between receives nothing. Pass nil only for a manual fill
    ///   where the caller has no specific origin to bind to.
    ///
    /// A `timeout` or `cancelled` outcome means the native side stopped
    /// waiting; it does not guarantee the in-page script wrote nothing.
    static func fill(
        _ payload: CardFillPayload,
        in webView: WKWebView,
        expectedOrigin: String?,
        timeout: TimeInterval
    ) async -> CardFillOutcome {
        // Never dispatch page work for a request that is already obsolete.
        if Task.isCancelled { return CardFillOutcome(reason: "cancelled") }
        if let expectedOrigin,
           SessionTransferService.normalizedOrigin(webView.url) != expectedOrigin {
            return CardFillOutcome(reason: "origin-changed")
        }
        let box = CallBox()
        webView.callAsyncJavaScript(
            JavaScriptInjectionService.cardFillBody(),
            arguments: ["card": payload.jsArguments, "expectedOrigin": expectedOrigin ?? ""],
            in: nil,
            in: .page
        ) { result in
            guard !box.isSettled else { return }
            box.isSettled = true
            switch result {
            case .success(let value):
                box.outcome = CardFillOutcome(jsResult: value)
            case .failure(let error):
                box.outcome = CardFillOutcome(reason: "js-error-\((error as NSError).code)")
            }
        }
        // Hard deadline: `callAsyncJavaScript` may never complete on a wedged
        // web content process, and a fill must never hang the UI behind it.
        let deadline = ContinuousClock.now.advanced(by: .seconds(timeout))
        while ContinuousClock.now < deadline {
            if box.isSettled { return box.outcome ?? CardFillOutcome(reason: "empty-result") }
            if Task.isCancelled {
                // Settle the latch so a late completion can't be mistaken
                // for this request's result.
                box.isSettled = true
                return CardFillOutcome(reason: "cancelled")
            }
            try? await Task.sleep(for: .milliseconds(12))
        }
        box.isSettled = true
        return CardFillOutcome(reason: "timeout")
    }

    /// One-shot latch, so a late completion handler can never settle a call
    /// that already timed out.
    @MainActor
    private final class CallBox {
        var isSettled: Bool = false
        var outcome: CardFillOutcome?
    }
}
