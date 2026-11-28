import LocalAuthentication
import Foundation

@Observable
@MainActor
final class BiometricService {
    private(set) var isUnlocked: Bool = false {
        didSet {
            // Card fills never run behind the lock screen: locking cancels
            // in-flight fills and blocks new ones until the next unlock.
            CardFillTasks.shared.isSuspended = !isUnlocked
            if !isUnlocked { CardFillTasks.shared.cancelAll() }
        }
    }
    private(set) var isAuthenticating: Bool = false
    private(set) var authenticationError: String?
    private(set) var biometricType: LABiometryType = .none

    private var activeContext: LAContext?
    private var activeAttemptID: UUID?

    func checkBiometricAvailability() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometricType = context.biometryType
        } else {
            biometricType = .none
        }
    }

    func authenticate() async -> Bool {
        guard !Task.isCancelled else { return false }
        if isUnlocked { return true }
        guard !isAuthenticating else { return false }

        let attemptID = UUID()
        let context = LAContext()
        context.localizedCancelTitle = "Cancel"
        activeAttemptID = attemptID
        activeContext = context
        isAuthenticating = true
        authenticationError = nil
        defer {
            // An old completion must not clear a newer attempt's state.
            if activeAttemptID == attemptID {
                activeAttemptID = nil
                activeContext = nil
                isAuthenticating = false
                context.invalidate()
            }
        }

        var availabilityError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &availabilityError) else {
            authenticationError = Self.message(for: availabilityError)
            return false
        }
        biometricType = context.biometryType

        do {
            let success = try await withTaskCancellationHandler {
                try Task.checkCancellation()
                return try await context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: "Unlock Sitch AI Browser to access your credentials"
                )
            } onCancel: {
                Task { @MainActor [weak self] in
                    guard self?.activeAttemptID == attemptID else { return }
                    self?.cancelAuthentication()
                }
            }
            guard activeAttemptID == attemptID, !Task.isCancelled else { return false }
            isUnlocked = success
            if !success { authenticationError = "Authentication failed. Try again." }
            return success
        } catch {
            guard activeAttemptID == attemptID, !Task.isCancelled else { return false }
            authenticationError = Self.message(for: error)
            return false
        }
    }

    func cancelAuthentication() {
        activeAttemptID = nil
        let context = activeContext
        activeContext = nil
        isAuthenticating = false
        context?.invalidate()
    }

    func lock() {
        cancelAuthentication()
        isUnlocked = false
        authenticationError = nil
    }

    private static func message(for error: Error?) -> String? {
        guard let error = error as? LAError else {
            return "Device authentication is unavailable. The app remains locked. Try again."
        }
        switch error.code {
        case .passcodeNotSet:
            return "Set a device passcode in iOS Settings, then return here to unlock."
        case .biometryNotAvailable, .biometryNotEnrolled:
            return "Set up a device passcode or biometrics in iOS Settings, then try again."
        case .biometryLockout:
            return "Biometrics are temporarily locked. Unlock your device with its passcode, then try again."
        case .userCancel, .appCancel, .systemCancel:
            return nil
        default:
            return "Authentication failed. The app remains locked. Try again."
        }
    }

    var biometricName: String {
        switch biometricType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        case .none: return "Device Passcode"
        @unknown default: return "Biometrics"
        }
    }
}
