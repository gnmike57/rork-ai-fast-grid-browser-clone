import Foundation
import SwiftData
import OSLog
import FoundationModels
import UIKit

/// Errors the router can surface. Deliberately terse — internal provider
/// details are logged, never thrown upward.
nonisolated enum IntelligenceError: Error, Sendable {
    case brainUnavailable
    case noKeysConfigured
    case malformedReply
    case allBrainsFailed
    /// A single brain attempt exceeded its time budget (stall guard).
    case timedOut
    /// The whole ask exceeded its total budget across all brain attempts.
    case totalTimedOut
}

/// Central router for every AI decision in the app. Picks the right "brain"
/// for a job (Apple on-device → Apple Private Cloud Compute → the user's own
/// API keys), rotates multiple keys per provider, cools down keys that hit
/// rate limits, and falls over to the next brain automatically.
///
/// On-device selection forbids cloud fallback. This router does not redact
/// caller-supplied text or images; callers and consent UI must account for
/// sensitive page content rather than promise automatic redaction.
@MainActor
@Observable
final class IntelligenceCenter {
    static let shared = IntelligenceCenter()

    // MARK: - Types

    /// Which brain serves a job.
    nonisolated enum AIBrain: String, CaseIterable, Identifiable, Sendable {
        case rorkCloud
        case onDevice
        case appleCloud
        case byokKey

        var id: String { rawValue }

        var label: String {
            switch self {
            case .rorkCloud: return "Rork Cloud"
            case .onDevice: return "On-device"
            case .appleCloud: return "Apple Cloud"
            case .byokKey: return "Your API keys"
            }
        }
    }

    /// Jobs with distinct routing preferences.
    nonisolated enum AIJob: String, CaseIterable, Identifiable, Sendable {
        /// Fast, frequent checks (fill verification summaries, small calls).
        case quick
        /// Login success/failure verdicts.
        case verdict
        /// Selector repair — the hardest reasoning in the app.
        case heal

        var id: String { rawValue }

        var label: String {
            switch self {
            case .quick: return "Quick checks"
            case .verdict: return "Login verdicts"
            case .heal: return "Fill repair"
            }
        }

        var settingsKey: String { "aiRoute.\(rawValue)" }

        var `default`: AIBrain {
            // Rork AI Cloud is the out-of-the-box default for every job —
            // no setup, no keys. On-device Apple Intelligence is the
            // offline fallback; BYOK remains available under Advanced.
            switch self {
            case .quick: return .rorkCloud
            case .verdict: return .rorkCloud
            case .heal: return .rorkCloud
            }
        }
    }

    nonisolated struct AIAnswer: Sendable {
        var text: String
        var brain: AIBrain
        /// Human-readable detail, e.g. "OpenAI · key 2/3".
        var brainDetail: String
    }

    private static let logger = Logger(subsystem: "FastFill", category: "Intelligence")

    // MARK: - State

    private(set) var onDeviceAvailable: Bool = false
    private(set) var onDeviceNote: String = "Checking…"
    private(set) var appleCloudAvailable: Bool = false
    private(set) var appleCloudNote: String = "Checking…"
    private(set) var rorkCloudAvailable: Bool = false
    private(set) var rorkCloudNote: String = "Checking…"

    /// Active BYOK providers (enabled only), sorted by sortOrder.
    private(set) var providers: [AIProviderConfig] = []

    private var modelContext: ModelContext?
    private let client = OpenAIChatClient()

    /// Key-level cooldowns, in-memory only: "<providerID>:<slot>" → until.
    private var cooldownUntil: [String: Date] = [:]
    private var routingRevision = UUID()

    private init() {}

    // MARK: - Wiring

    /// Called once from the browser view model after it receives a context.
    func attach(context: ModelContext) {
        modelContext = context
        refreshProviders()
        refreshAvailability()
    }

    func refreshProviders() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<AIProviderConfig>(sortBy: [SortDescriptor(\.sortOrder)])
        let all = (try? modelContext.fetch(descriptor)) ?? []
        providers = all.filter { $0.isEnabled }
    }

    var hasUsableKeys: Bool {
        providers.contains { $0.keyCount > 0 }
    }

    /// The Rork Cloud model every job uses by default.
    nonisolated static let rorkCloudModel = "google/gemini-2.5-flash"

    /// Re-polls Apple model availability (on-device + Private Cloud Compute)
    /// and the Rork Cloud wiring. Cheap; call on settings open and app
    /// foreground.
    func refreshAvailability() {
        let onDevice = SystemLanguageModel.default
        switch onDevice.availability {
        case .available:
            onDeviceAvailable = true
            onDeviceNote = "Ready"
        case .unavailable(let reason):
            onDeviceAvailable = false
            onDeviceNote = Self.reasonText(reason)
        }

        // Rork AI Cloud is available when the build injected the toolkit
        // endpoint and its delegated secret. The values are empty in source
        // and filled in by the build pipeline.
        let toolkitBase = Config.EXPO_PUBLIC_TOOLKIT_URL.trimmingCharacters(in: .whitespacesAndNewlines)
        let toolkitSecret = Config.EXPO_PUBLIC_RORK_TOOLKIT_SECRET_KEY.trimmingCharacters(in: .whitespacesAndNewlines)
        rorkCloudAvailable = !toolkitBase.isEmpty && !toolkitSecret.isEmpty
        rorkCloudNote = rorkCloudAvailable
            ? "Ready — built-in, no setup"
            : "Unavailable on this build"

        // Private Cloud Compute is real on iOS 27. It needs Apple
        // Intelligence (same device/region prerequisite as the on-device
        // model) plus a network connection and the managed PCC entitlement.
        // The full integration lives in `AppleCloudBrain`, compiled in behind
        // FASTFILL_PCC_SDK (defined only when the toolchain has the iOS 27
        // SDK — see project.pbxproj). On the current iOS 26 SDK the symbol
        // doesn't exist, so the brain reports honestly and the router falls
        // over to on-device / your keys instead of pretending.
        if #available(iOS 27.0, *) {
            #if FASTFILL_PCC_SDK
            appleCloudAvailable = onDeviceAvailable
            appleCloudNote = onDeviceAvailable
                ? "Ready — Apple's server model"
                : "Needs Apple Intelligence turned on"
            #else
            appleCloudAvailable = false
            appleCloudNote = "Not available — requires iOS 27"
            #endif
        } else {
            appleCloudAvailable = false
            appleCloudNote = "Not available — requires iOS 27"
        }
    }

    private static func reasonText(_ reason: Any) -> String {
        // Availability reasons differ between models; describe generically.
        let raw = String(describing: reason)
        switch raw {
        case "deviceNotEligible": return "This device isn't eligible"
        case "appleIntelligenceNotEnabled": return "Turn on Apple Intelligence in Settings"
        case "modelNotReady", "systemNotReady": return "Model is preparing — try again shortly"
        default: return "Unavailable (\(raw))"
        }
    }

    // MARK: - Routing

    nonisolated static let pageDataNotice = "AI requests can include page structure, visible text and page addresses. Screenshots are optional and can contain personal details or revealed passwords; automatic redaction is not guaranteed. Cloud routes send this content to the selected or fallback provider."
    nonisolated static let routingNotice = "On-device means local-only: if unavailable, no cloud is tried. Choose it for every job to keep AI requests on this device. Other choices allow fallback to available brains. Routing changes stop further retries, but cannot recall requests already sent."
    nonisolated static let screenshotNotice = "Screenshots can include sensitive visible content, including revealed passwords. Enable only if you accept sharing that content with the configured AI route. Off by default; this updated disclosure requires a fresh opt-in."

    func preferredBrain(for job: AIJob) -> AIBrain {
        let raw = UserDefaults.standard.string(forKey: job.settingsKey) ?? job.default.rawValue
        return AIBrain(rawValue: raw) ?? job.default
    }

    func setPreferredBrain(_ brain: AIBrain, for job: AIJob) {
        guard preferredBrain(for: job) != brain else { return }
        UserDefaults.standard.set(brain.rawValue, forKey: job.settingsKey)
        routingRevision = UUID()
    }

    /// Orders available brains. Cloud-capable jobs may fail over; local-only
    /// requests explicitly disable cloud fallback, even if Apple is unavailable.
    nonisolated static func attemptOrder(
        preferred: AIBrain,
        rorkOK: Bool,
        onDeviceOK: Bool,
        cloudOK: Bool,
        keysOK: Bool,
        allowCloudFallback: Bool = true
    ) -> [AIBrain] {
        if !allowCloudFallback { return onDeviceOK ? [.onDevice] : [] }
        var order: [AIBrain] = [preferred]
        for brain in [AIBrain.rorkCloud, .onDevice, .appleCloud, .byokKey] where !order.contains(brain) {
            order.append(brain)
        }
        return order.filter { brain in
            switch brain {
            case .rorkCloud: return rorkOK
            case .onDevice: return onDeviceOK
            case .appleCloud: return cloudOK
            case .byokKey: return keysOK
            }
        }
    }

    // MARK: - Asking

    /// Routes a text question to the best available brain for the job,
    /// escalating automatically on failure. Throws `allBrainsFailed` only
    /// after every configured brain has been tried.
    func ask(job: AIJob, system: String, user: String) async throws -> AIAnswer {
        try await ask(job: job, system: system, user: user, imageJPEG: nil)
    }

    /// Same as `ask`, optionally attaching a JPEG screenshot. Passwords must
    /// never be in the image or the prompt. Apple brains use native picture
    /// input on an iOS 27 SDK build and fall back to the text prompt (which
    /// already includes OCR) on the current toolchain.
    ///
    /// Time budgets request cooperative cancellation. A non-cooperative SDK
    /// call can take longer to return; cancellation must never start a fallback.
    func ask(job: AIJob, system: String, user: String, imageJPEG: Data?) async throws -> AIAnswer {
        do {
            return try await withTimeout(Self.totalAskBudget) {
                try await self.askWithinBudget(job: job, system: system, user: user, imageJPEG: imageJPEG)
            }
        } catch IntelligenceError.timedOut {
            throw IntelligenceError.totalTimedOut
        }
    }

    /// Per-attempt and per-brain time budgets for the stall guards.
    nonisolated static let brainAttemptBudget: Duration = .seconds(15)
    nonisolated static let totalAskBudget: Duration = .seconds(30)

    private func askWithinBudget(
        job: AIJob,
        system: String,
        user: String,
        imageJPEG: Data?
    ) async throws -> AIAnswer {
        try Task.checkCancellation()
        refreshProviders()
        let preferred = preferredBrain(for: job)
        let revision = routingRevision
        let order = Self.attemptOrder(
            preferred: preferred,
            rorkOK: rorkCloudAvailable,
            onDeviceOK: onDeviceAvailable,
            cloudOK: appleCloudAvailable,
            keysOK: hasUsableKeys,
            allowCloudFallback: preferred != .onDevice
        )
        guard !order.isEmpty else { throw IntelligenceError.brainUnavailable }
        var lastError: Error = IntelligenceError.allBrainsFailed
        for brain in order {
            try validateRequestPolicy(job: job, preferred: preferred, revision: revision)
            do {
                let text: String
                let detail: String
                switch brain {
                case .rorkCloud:
                    (text, detail) = try await withTimeout(Self.brainAttemptBudget) {
                        try self.validateRequestPolicy(job: job, preferred: preferred, revision: revision)
                        try self.validateScreenshotConsent(imageJPEG)
                        let answer = try await self.askRorkCloud(system: system, user: user, imageJPEG: imageJPEG)
                        return (answer, "Rork Cloud")
                    }
                case .onDevice:
                    (text, detail) = try await withTimeout(Self.brainAttemptBudget) {
                        try self.validateRequestPolicy(job: job, preferred: preferred, revision: revision)
                        try self.validateScreenshotConsent(imageJPEG)
                        let answer = try await self.askApple(cloud: false, system: system, user: user, imageJPEG: imageJPEG)
                        return (answer, "On-device")
                    }
                case .appleCloud:
                    (text, detail) = try await withTimeout(Self.brainAttemptBudget) {
                        try self.validateRequestPolicy(job: job, preferred: preferred, revision: revision)
                        try self.validateScreenshotConsent(imageJPEG)
                        let answer = try await self.askApple(cloud: true, system: system, user: user, imageJPEG: imageJPEG)
                        return (answer, "Apple Cloud")
                    }
                case .byokKey:
                    (text, detail) = try await withTimeout(Self.brainAttemptBudget) {
                        try await self.askBYOK(system: system, user: user, imageJPEG: imageJPEG, revision: revision)
                    }
                }
                try validateRequestPolicy(job: job, preferred: preferred, revision: revision)
                return AIAnswer(text: text, brain: brain, brainDetail: detail)
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                try validateRequestPolicy(job: job, preferred: preferred, revision: revision)
                Self.logger.log("Brain \(brain.rawValue, privacy: .public) failed for job \(job.rawValue, privacy: .public)")
                lastError = error
                continue
            }
        }
        throw lastError
    }

    private func validateRequestPolicy(job: AIJob, preferred: AIBrain, revision: UUID) throws {
        try Task.checkCancellation()
        guard routingRevision == revision, preferredBrain(for: job) == preferred else {
            throw CancellationError()
        }
    }

    private func validateScreenshotConsent(_ imageJPEG: Data?) throws {
        guard imageJPEG == nil || SuccessJudgeEngine.visionConsentGranted else {
            throw CancellationError()
        }
    }

    /// Races `operation` against a cancellation budget. Structured concurrency
    /// still waits for a cancelled child to finish before this function returns.
    private func withTimeout<T: Sendable>(
        _ budget: Duration,
        operation: @escaping @MainActor @Sendable () async throws -> T
    ) async throws -> T {
        try Task.checkCancellation()
        return try await withThrowingTaskGroup(of: T.self) { group in
            group.addTask {
                try Task.checkCancellation()
                return try await operation()
            }
            group.addTask {
                try await Task.sleep(for: budget)
                throw IntelligenceError.timedOut
            }
            defer { group.cancelAll() }
            guard let result = try await group.next() else {
                throw IntelligenceError.timedOut
            }
            try Task.checkCancellation()
            return result
        }
    }

    // MARK: - Rork AI Cloud brain

    /// The app's built-in brain: Gemini 2.5 Flash through the Rork toolkit
    /// proxy (OpenAI-compatible chat endpoint). Uses the build-injected
    /// endpoint + delegated secret; costs ride the project's cloud credits.
    private func askRorkCloud(system: String, user: String, imageJPEG: Data?) async throws -> String {
        let base = Config.EXPO_PUBLIC_TOOLKIT_URL.trimmingCharacters(in: .whitespacesAndNewlines)
        let secret = Config.EXPO_PUBLIC_RORK_TOOLKIT_SECRET_KEY.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !base.isEmpty, !secret.isEmpty else {
            throw IntelligenceError.brainUnavailable
        }
        return try await client.chat(
            system: system,
            user: user,
            imageJPEG: imageJPEG,
            endpoint: .init(
                baseURL: base + "/v2/vercel/v1",
                apiKey: secret,
                model: Self.rorkCloudModel
            )
        )
    }

    /// Asks for a JSON reply and decodes it. On a malformed reply, retries
    /// once with a sharper instruction before failing over.
    func askJSON<T: Decodable & Sendable>(job: AIJob, system: String, user: String, as type: T.Type) async throws -> (T, AIAnswer) {
        try await askJSON(job: job, system: system, user: user, imageJPEG: nil, as: type)
    }

    /// Total budget for a JSON ask including its one retry — keeps the
    /// judge/heal stall guard tight even when a malformed reply forces the
    /// sharper retry prompt.
    nonisolated static let jsonAskBudget: Duration = .seconds(45)

    func askJSON<T: Decodable & Sendable>(
        job: AIJob,
        system: String,
        user: String,
        imageJPEG: Data?,
        as type: T.Type
    ) async throws -> (T, AIAnswer) {
        let preferred = preferredBrain(for: job)
        let revision = routingRevision
        return try await withTimeout(Self.jsonAskBudget) {
            try self.validateRequestPolicy(job: job, preferred: preferred, revision: revision)
            var answer = try await self.ask(job: job, system: system + Self.jsonContract, user: user, imageJPEG: imageJPEG)
            if let value = Self.decodeJSON(T.self, from: answer.text) {
                return (value, answer)
            }
            try self.validateRequestPolicy(job: job, preferred: preferred, revision: revision)
            answer = try await self.ask(
                job: job,
                system: system + Self.jsonContract + "\nYour previous reply was not valid JSON. Reply with ONLY the JSON object.",
                user: user,
                imageJPEG: imageJPEG
            )
            guard let value = Self.decodeJSON(T.self, from: answer.text) else {
                throw IntelligenceError.malformedReply
            }
            return (value, answer)
        }
    }

    private static let jsonContract = """

    Reply with ONLY a single JSON object. No markdown, no code fences, no commentary.
    """

    // MARK: - Apple brains (on-device + Private Cloud Compute)

    private func askApple(cloud: Bool, system: String, user: String, imageJPEG: Data?) async throws -> String {
        if cloud {
            guard #available(iOS 27.0, *), appleCloudAvailable else {
                throw IntelligenceError.brainUnavailable
            }
            return try await AppleCloudBrain.respond(system: system, user: user, imageJPEG: imageJPEG)
        }
        guard onDeviceAvailable else { throw IntelligenceError.brainUnavailable }
        return try await respondOnDevice(system: system, user: user, imageJPEG: imageJPEG)
    }

    private func respondOnDevice(system: String, user: String, imageJPEG: Data?) async throws -> String {
        let session = LanguageModelSession(instructions: system)
        #if FASTFILL_PCC_SDK
        if #available(iOS 27.0, *), let imageJPEG, let image = UIImage(data: imageJPEG), let cg = image.cgImage {
            return try await session.respond {
                user
                Attachment(cg)
            }.content
        }
        #endif
        return try await session.respond(to: user).content
    }

    // MARK: - BYOK brain

    /// Walks enabled providers in user order; within a provider, rotates key
    /// slots round-robin, skipping keys in cooldown. Rate-limit and 5xx
    /// responses cool the key for 2 minutes; unauthorized for 1 hour.
    private struct ProviderSnapshot {
        let id: String
        let baseURL: String
        let modelName: String
        let displayName: String
        let keyCount: Int
        let rotationIndex: Int

        init(_ provider: AIProviderConfig) {
            id = provider.id
            baseURL = provider.baseURL
            modelName = provider.modelName
            displayName = provider.displayName
            keyCount = provider.keyCount
            rotationIndex = provider.rotationIndex
        }
    }

    private func currentProvider(matching snapshot: ProviderSnapshot) -> AIProviderConfig? {
        providers.first {
            !$0.isDeleted && $0.isEnabled && $0.id == snapshot.id
                && $0.keyCount == snapshot.keyCount && $0.baseURL == snapshot.baseURL
                && $0.modelName == snapshot.modelName
        }
    }

    private func askBYOK(system: String, user: String, imageJPEG: Data?, revision: UUID) async throws -> (String, String) {
        try Task.checkCancellation()
        let snapshots = providers.filter { !$0.isDeleted && $0.isEnabled && $0.keyCount > 0 }.map(ProviderSnapshot.init)
        guard !snapshots.isEmpty else { throw IntelligenceError.noKeysConfigured }
        var lastError: Error = IntelligenceError.noKeysConfigured
        cooldownUntil = cooldownUntil.filter { $0.value > Date() }

        for snapshot in snapshots {
            // Never use a mutable model's key count for arithmetic after an
            // await: editing/deleting the provider may set that count to zero.
            guard let start = Self.pickSlot(keyCount: snapshot.keyCount, startAt: snapshot.rotationIndex, cooling: []) else { continue }
            var slot = start
            for _ in 0..<snapshot.keyCount {
                try Task.checkCancellation()
                try validateScreenshotConsent(imageJPEG)
                guard routingRevision == revision, currentProvider(matching: snapshot) != nil else {
                    throw CancellationError()
                }
                let nextSlot = slot == snapshot.keyCount - 1 ? 0 : slot + 1
                defer { slot = nextSlot }
                let cooldownKey = "\(snapshot.id):\(slot)"
                if let until = cooldownUntil[cooldownKey], until > Date() { continue }
                guard let apiKey = LLMKeyVault.shared.key(providerID: snapshot.id, slot: slot) else { continue }
                do {
                    let text = try await client.chat(
                        system: system,
                        user: user,
                        imageJPEG: imageJPEG,
                        endpoint: .init(baseURL: snapshot.baseURL, apiKey: apiKey, model: snapshot.modelName)
                    )
                    try Task.checkCancellation()
                    guard routingRevision == revision,
                          let current = currentProvider(matching: snapshot),
                          LLMKeyVault.shared.key(providerID: snapshot.id, slot: slot) == apiKey else {
                        throw CancellationError()
                    }
                    current.rotationIndex = nextSlot
                    // Rotation is a hint, not a prerequisite for accepting a
                    // valid response. Persistence failure must still be visible.
                    do { try modelContext?.save() }
                    catch { Self.logger.error("Could not persist API-key rotation") }
                    return (text, "\(snapshot.displayName) · key \(slot + 1)/\(snapshot.keyCount)")
                } catch is CancellationError {
                    throw CancellationError()
                } catch {
                    try Task.checkCancellation()
                    guard routingRevision == revision,
                          currentProvider(matching: snapshot) != nil,
                          LLMKeyVault.shared.key(providerID: snapshot.id, slot: slot) == apiKey else {
                        throw CancellationError()
                    }
                    lastError = error
                    if let clientError = error as? LLMClientError {
                        if clientError.isRotatable {
                            cooldownUntil[cooldownKey] = Date().addingTimeInterval(120)
                        }
                        if clientError == .unauthorized {
                            cooldownUntil[cooldownKey] = Date().addingTimeInterval(3600)
                        }
                    }
                }
            }
        }
        throw lastError
    }

    // MARK: - Key slot utilities (pure — unit-tested)

    /// Round-robin slot picker that skips cooled-down keys. `cooling` holds
    /// the slots currently in cooldown. Returns nil when every slot is cold.
    nonisolated static func pickSlot(keyCount: Int, startAt: Int, cooling: Set<Int>) -> Int? {
        guard keyCount > 0 else { return nil }
        let remainder = startAt % keyCount
        var slot = remainder < 0 ? remainder + keyCount : remainder
        for _ in 0..<keyCount {
            if !cooling.contains(slot) { return slot }
            slot = (slot + 1) % keyCount
        }
        return nil
    }

    // MARK: - JSON extraction (pure — unit-tested)

    /// Extracts a JSON object substring from a chatty model reply — strips
    /// code fences and leading/trailing prose.
    nonisolated static func extractJSONObject(from text: String) -> String? {
        var trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("```") {
            let lines = trimmed.components(separatedBy: .newlines).filter { !$0.hasPrefix("```") }
            trimmed = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        guard let open = trimmed.firstIndex(of: "{"),
              let close = trimmed.lastIndex(of: "}"),
              open < close else { return nil }
        return String(trimmed[open...close])
    }

    nonisolated static func decodeJSON<T: Decodable>(_ type: T.Type, from text: String) -> T? {
        guard let json = extractJSONObject(from: text),
              let data = json.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - AI run log

    /// Appends a plain-English entry to the AI run log (Settings →
    /// Intelligence → Activity).
    func log(kind: String, domain: String, sessionTag: String, brain: String, summary: String, succeeded: Bool) {
        guard let modelContext else { return }
        modelContext.insert(AIRepairEvent(
            domain: domain,
            sessionTag: sessionTag,
            kind: kind,
            brain: brain,
            summary: summary,
            succeeded: succeeded
        ))
        try? modelContext.save()
    }
}

/// Real Apple Private Cloud Compute integration (iOS 27+). Isolated in its
/// own availability-gated type so the rest of the app compiles on iOS 26 and
/// this brain activates automatically for iOS 27 users on a build made with
/// the iOS 27 SDK.
@available(iOS 27.0, *)
enum AppleCloudBrain {
    static func respond(system: String, user: String) async throws -> String {
        #if FASTFILL_PCC_SDK
        // Real Private Cloud Compute call. One-line model swap vs. the
        // on-device session — same unified FoundationModels API.
        return try await respond(system: system, user: user, imageJPEG: nil)
        #else
        throw IntelligenceError.brainUnavailable
        #endif
    }

    static func respond(system: String, user: String, imageJPEG: Data?) async throws -> String {
        #if FASTFILL_PCC_SDK
        let session = LanguageModelSession(model: PrivateCloudComputeLanguageModel())
        if let imageJPEG, let image = UIImage(data: imageJPEG), let cg = image.cgImage {
            return try await session.respond {
                system + "\n\n" + user
                Attachment(cg)
            }.content
        }
        let combined = system + "\n\n" + user
        return try await session.respond(to: combined).content
        #else
        throw IntelligenceError.brainUnavailable
        #endif
    }
}
