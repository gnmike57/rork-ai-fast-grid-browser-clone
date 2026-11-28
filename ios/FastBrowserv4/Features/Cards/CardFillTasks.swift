import Foundation

/// Owns every in-flight card fill so a newer request for the same window
/// supersedes the older one, and locking the app cancels all of them.
///
/// Cancellation stops native waiting and prevents further page dispatch; it
/// cannot recall a page script that is already running. The fill script
/// itself re-checks the page origin, which is what bounds that window.
@MainActor
final class CardFillTasks {
    static let shared = CardFillTasks()
    private init() {}

    private struct Entry {
        let token: UUID
        let cancel: () -> Void
    }

    private var entries: [String: Entry] = [:]

    /// True while the app is locked. Starts suspended so nothing fills before
    /// the first unlock; `BiometricService` lifts it.
    var isSuspended: Bool = true

    /// Runs `operation` under `key`, cancelling whatever was running there.
    /// While suspended the operation is not started and `fallback` is
    /// returned instead.
    @discardableResult
    func run<T: Sendable>(
        _ key: String,
        fallback: T,
        operation: @escaping @MainActor () async -> T
    ) -> Task<T, Never> {
        entries.removeValue(forKey: key)?.cancel()
        guard !isSuspended else { return Task { fallback } }
        let token = UUID()
        let task = Task { @MainActor [weak self] () -> T in
            let value = await operation()
            if let self, self.entries[key]?.token == token {
                self.entries.removeValue(forKey: key)
            }
            return value
        }
        entries[key] = Entry(token: token, cancel: { task.cancel() })
        return task
    }

    func cancel(_ key: String) {
        entries.removeValue(forKey: key)?.cancel()
    }

    /// Cancels every pending fill — called when the app locks.
    func cancelAll() {
        let pending = entries.values
        entries.removeAll()
        for entry in pending { entry.cancel() }
    }
}
