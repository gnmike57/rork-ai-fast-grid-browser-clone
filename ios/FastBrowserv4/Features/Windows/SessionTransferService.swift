import Foundation
import WebKit

/// A saved browser session: full cookie jar for the captured window plus the
/// current page's origin-scoped local/session storage. Written to a single
/// file the user picks in Files, and reloadable into one or many windows.
nonisolated struct SessionSnapshot: Codable, Sendable {
    var version: Int
    var savedAt: Date
    var href: String
    var origin: String
    var cookies: [CookieData]
    var localStorage: [String: String]
    var sessionStorage: [String: String]
}

/// Codable projection of an `HTTPCookie`. Only the fields needed to
/// reconstruct a login are stored; HTTPOnly can't be re-set via the public
/// properties API so it is intentionally omitted.
nonisolated struct CookieData: Codable, Sendable {
    var name: String
    var value: String
    var domain: String
    var path: String
    var expires: Double?
    var isSecure: Bool
    var sameSite: String?

    init(_ cookie: HTTPCookie) {
        name = cookie.name
        value = cookie.value
        domain = cookie.domain
        path = cookie.path
        expires = cookie.expiresDate?.timeIntervalSince1970
        isSecure = cookie.isSecure
        sameSite = cookie.sameSitePolicy?.rawValue
    }

    var httpCookie: HTTPCookie? {
        var props: [HTTPCookiePropertyKey: Any] = [
            .name: name,
            .value: value,
            .domain: domain,
            .path: path.isEmpty ? "/" : path
        ]
        if let expires { props[.expires] = Date(timeIntervalSince1970: expires) }
        if isSecure { props[.secure] = "TRUE" }
        if let sameSite { props[.sameSitePolicy] = HTTPCookieStringPolicy(rawValue: sameSite) }
        return HTTPCookie(properties: props)
    }
}

/// Captures and restores browser sessions across isolated data stores.
/// Cookies transfer in full; local/session storage is best-effort and only
/// applies once a target window has loaded the snapshot's origin.
@MainActor
final class SessionTransferService {
    static let shared = SessionTransferService()
    private init() {}

    static let fileExtension = "fast6session"

    /// Snapshots waiting for their target store to land on the right origin
    /// so their storage can be injected. Keyed by data-store identity.
    private struct PendingStorage {
        let token: UUID
        let snapshot: SessionSnapshot
        /// Normalized origin (scheme://host[:port]) the storage belongs to.
        let origin: String
        let queuedAt: Date
    }
    private var pendingStorage: [UUID: PendingStorage] = [:]
    /// Stores with an injection currently evaluating, so a second didFinish
    /// can't inject the same snapshot twice.
    private var injectionsInFlight: Set<UUID> = []

    /// Queued storage that never found its origin is dropped after this long,
    /// so a stale snapshot can't inject into a page visited much later.
    nonisolated static let pendingLifetime: TimeInterval = 5 * 60

    /// Upper bounds for an imported file. Generous for real sessions, but
    /// stops a hostile or corrupt file from exhausting memory or the store.
    nonisolated static let maxCookies = 5_000
    nonisolated static let maxStorageBytes = 10 * 1024 * 1024

    // MARK: - Origins

    /// Full web origin — lowercased scheme and host plus a non-default port —
    /// or nil for anything that is not an http(s) URL with a host. Two URLs
    /// share storage only when these strings are equal; comparing hosts alone
    /// would treat `https://a.com` and `https://a.com:8443` (or `http://a.com`)
    /// as the same site.
    nonisolated static func normalizedOrigin(_ url: URL?) -> String? {
        guard let url,
              let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              let host = url.host?.lowercased(), !host.isEmpty else { return nil }
        let defaultPort = scheme == "https" ? 443 : 80
        let hostPart = host.contains(":") && !host.hasPrefix("[") ? "[\(host)]" : host
        if let port = url.port, port != defaultPort {
            return "\(scheme)://\(hostPart):\(port)"
        }
        return "\(scheme)://\(hostPart)"
    }

    nonisolated static func normalizedOrigin(_ string: String) -> String? {
        normalizedOrigin(URL(string: string))
    }

    // MARK: - Capture

    func capture(from webView: WKWebView) async -> SessionSnapshot {
        let cookies = await allCookies(from: webView.configuration.websiteDataStore)
        var storage = await captureStorage(from: webView)
        // Page storage is only kept when it is internally consistent: the
        // script's reported origin must be a real web origin that matches its
        // own href, and the window must still be on that origin after the
        // awaits (a navigation mid-capture would otherwise mix documents).
        if let captured = storage {
            let reported = Self.normalizedOrigin(captured.origin)
            let fromHref = Self.normalizedOrigin(captured.href)
            let current = Self.normalizedOrigin(webView.url)
            if reported == nil || reported != fromHref || reported != current {
                storage = nil
            }
        }
        return SessionSnapshot(
            version: 1,
            savedAt: Date(),
            href: storage?.href ?? webView.url?.absoluteString ?? "",
            origin: storage.flatMap { Self.normalizedOrigin($0.origin) } ?? "",
            cookies: cookies.map(CookieData.init),
            localStorage: storage?.localStorage ?? [:],
            sessionStorage: storage?.sessionStorage ?? [:]
        )
    }

    private func allCookies(from store: WKWebsiteDataStore) async -> [HTTPCookie] {
        await withCheckedContinuation { (cont: CheckedContinuation<[HTTPCookie], Never>) in
            store.httpCookieStore.getAllCookies { cont.resume(returning: $0) }
        }
    }

    private struct StorageCapture {
        let origin: String
        let href: String
        let localStorage: [String: String]
        let sessionStorage: [String: String]
    }

    private func captureStorage(from webView: WKWebView) async -> StorageCapture? {
        let raw = try? await webView.evaluateJavaScript(JavaScriptInjectionService.sessionStorageCaptureScript())
        guard let json = raw as? String,
              let data = json.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return StorageCapture(
            origin: dict["origin"] as? String ?? "",
            href: dict["href"] as? String ?? "",
            localStorage: dict["localStorage"] as? [String: String] ?? [:],
            sessionStorage: dict["sessionStorage"] as? [String: String] ?? [:]
        )
    }

    // MARK: - Restore

    /// Writes every cookie into the target store and queues the snapshot's
    /// storage for injection on the next load of its origin.
    func applyCookies(_ snapshot: SessionSnapshot, toStoreID storeID: UUID) async {
        await applyCookies(snapshot, to: WKWebsiteDataStore(forIdentifier: storeID), storeID: storeID)
    }

    /// Same, but against a store instance the caller already holds. Prefer a
    /// rendered web view's own `configuration.websiteDataStore`: a second
    /// `WKWebsiteDataStore(forIdentifier:)` instance is not guaranteed to
    /// publish cookie writes into a web view that is already running on that
    /// identity, which silently loses the clone.
    func applyCookies(_ snapshot: SessionSnapshot, to store: WKWebsiteDataStore, storeID: UUID) async {
        for cookieData in snapshot.cookies {
            guard let cookie = cookieData.httpCookie else { continue }
            await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
                store.httpCookieStore.setCookie(cookie) { cont.resume() }
            }
        }
        let hasStorage = !snapshot.localStorage.isEmpty || !snapshot.sessionStorage.isEmpty
        if hasStorage, let origin = Self.normalizedOrigin(snapshot.origin) {
            pendingStorage[storeID] = PendingStorage(
                token: UUID(),
                snapshot: snapshot,
                origin: origin,
                queuedAt: Date()
            )
        } else {
            // No storage, or storage without a valid origin: never queue
            // something that can't be bound to exactly one site.
            pendingStorage.removeValue(forKey: storeID)
        }
    }

    /// Called from each web view's `didFinish`. When the window has landed on
    /// the snapshot's exact origin, injects the stored keys then reloads once
    /// so a single-page app boots with both cookies and storage in place.
    ///
    /// The page re-checks `location.origin` before writing, because the
    /// document can change between this check and script execution. The
    /// pending entry is consumed only after the page reports success (or a
    /// definitive failure), so a navigation race keeps it for the next load.
    func applyPendingStorageIfNeeded(storeID: UUID, webView: WKWebView) {
        guard let pending = pendingStorage[storeID] else { return }
        if Date().timeIntervalSince(pending.queuedAt) > Self.pendingLifetime {
            pendingStorage.removeValue(forKey: storeID)
            return
        }
        guard !injectionsInFlight.contains(storeID),
              Self.normalizedOrigin(webView.url) == pending.origin else { return }
        guard let localJSON = Self.jsonObjectLiteral(pending.snapshot.localStorage),
              let sessionJSON = Self.jsonObjectLiteral(pending.snapshot.sessionStorage),
              let originJSON = Self.jsonStringLiteral(pending.origin) else {
            pendingStorage.removeValue(forKey: storeID)
            return
        }
        let js = JavaScriptInjectionService.sessionStorageRestoreScript(
            expectedOriginJSON: originJSON,
            localStorageJSON: localJSON,
            sessionStorageJSON: sessionJSON
        )
        injectionsInFlight.insert(storeID)
        let token = pending.token
        webView.evaluateJavaScript(js) { [weak self, weak webView] result, error in
            Task { @MainActor in
                guard let self else { return }
                self.injectionsInFlight.remove(storeID)
                // A newer snapshot replaced (or cleared) this one meanwhile:
                // leave the newer entry alone and don't reload for the old one.
                guard self.pendingStorage[storeID]?.token == token else { return }
                let outcome = Self.restoreOutcome(result: result, error: error)
                switch outcome {
                case .restored:
                    self.pendingStorage.removeValue(forKey: storeID)
                    webView?.reload()
                case .originMismatch:
                    // The document moved on before the script ran; keep the
                    // snapshot for the next load of the right origin.
                    break
                case .failed:
                    // Storage unavailable or a script error. Drop it so a
                    // broken page can't loop reload → retry, and don't
                    // reload: nothing was restored.
                    self.pendingStorage.removeValue(forKey: storeID)
                }
            }
        }
    }

    enum RestoreOutcome: Equatable { case restored, originMismatch, failed }

    nonisolated static func restoreOutcome(result: Any?, error: Error?) -> RestoreOutcome {
        guard error == nil,
              let json = result as? String,
              let data = json.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return .failed
        }
        if dict["restored"] as? Bool == true { return .restored }
        if dict["reason"] as? String == "origin" { return .originMismatch }
        return .failed
    }

    /// Drops any queued storage — used when a fresh load is issued so a stale
    /// snapshot can't inject into an unrelated page.
    func clearPending(storeID: UUID) {
        pendingStorage.removeValue(forKey: storeID)
    }

    /// Called when the user navigates a window somewhere new. Queued storage
    /// survives only when the destination is the snapshot's own origin (the
    /// Load Session flow itself navigates there).
    func clearPendingIfNavigatingAway(storeID: UUID, to url: URL) {
        guard let pending = pendingStorage[storeID] else { return }
        if Self.normalizedOrigin(url) != pending.origin {
            pendingStorage.removeValue(forKey: storeID)
        }
    }

    // MARK: - Verification

    /// Cookie names actually present in a store for `host`. Compared against
    /// the donor's names to prove a clone landed instead of assuming it did.
    func cookieNames(in store: WKWebsiteDataStore, matchingHost host: String?) async -> Set<String> {
        let cookies = await allCookies(from: store)
        guard let host = SessionCarry.normalizedHost(host) else { return Set(cookies.map(\.name)) }
        return Set(cookies.filter { Self.cookieDomain($0.domain, matchesHost: host) }.map(\.name))
    }

    /// Cookie names in a captured snapshot that apply to `host`.
    nonisolated static func cookieNames(in snapshot: SessionSnapshot, matchingHost host: String?) -> Set<String> {
        guard let host = SessionCarry.normalizedHost(host) else { return Set(snapshot.cookies.map(\.name)) }
        return Set(snapshot.cookies.filter { cookieDomain($0.domain, matchesHost: host) }.map(\.name))
    }

    /// Standard cookie-domain matching: an exact host match, or any subdomain
    /// of a domain-scoped cookie (`.example.com` covers `app.example.com`).
    nonisolated static func cookieDomain(_ domain: String, matchesHost host: String) -> Bool {
        let bare = domain.hasPrefix(".") ? String(domain.dropFirst()) : domain
        guard let cookieHost = SessionCarry.normalizedHost(bare),
              let target = SessionCarry.normalizedHost(host) else { return false }
        return target == cookieHost || target.hasSuffix("." + cookieHost)
    }

    // MARK: - Encoding

    nonisolated static func encode(_ snapshot: SessionSnapshot) -> Data? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(snapshot)
    }

    /// Decodes and semantically validates a session file. Rejects unknown
    /// versions, non-web addresses, an origin that disagrees with its page
    /// address, and oversized payloads.
    nonisolated static func decode(_ data: Data) -> SessionSnapshot? {
        guard data.count <= maxStorageBytes * 3,
              let snapshot = try? JSONDecoder().decode(SessionSnapshot.self, from: data) else { return nil }
        return validated(snapshot)
    }

    nonisolated static func validated(_ snapshot: SessionSnapshot) -> SessionSnapshot? {
        guard snapshot.version == 1 else { return nil }
        guard snapshot.cookies.count <= maxCookies else { return nil }
        if !snapshot.href.isEmpty, normalizedOrigin(snapshot.href) == nil { return nil }
        let hasStorage = !snapshot.localStorage.isEmpty || !snapshot.sessionStorage.isEmpty
        if hasStorage || !snapshot.origin.isEmpty {
            guard let origin = normalizedOrigin(snapshot.origin),
                  origin == normalizedOrigin(snapshot.href) else { return nil }
        }
        let storageBytes = (snapshot.localStorage.merging(snapshot.sessionStorage) { a, _ in a })
            .reduce(0) { $0 + $1.key.utf8.count + $1.value.utf8.count }
        guard storageBytes <= maxStorageBytes else { return nil }
        for cookie in snapshot.cookies {
            guard !cookie.name.isEmpty, !cookie.domain.isEmpty else { return nil }
        }
        return snapshot
    }

    /// Serializes a `[String:String]` into a JS object literal for injection.
    nonisolated static func jsonObjectLiteral(_ dict: [String: String]) -> String? {
        guard let data = try? JSONSerialization.data(withJSONObject: dict),
              let json = String(data: data, encoding: .utf8) else { return nil }
        return json
    }

    /// A single string as a JSON string literal, safe to embed in a script.
    nonisolated static func jsonStringLiteral(_ value: String) -> String? {
        guard let data = try? JSONSerialization.data(withJSONObject: [value]),
              let json = String(data: data, encoding: .utf8),
              json.hasPrefix("["), json.hasSuffix("]") else { return nil }
        return String(json.dropFirst().dropLast())
    }
}
