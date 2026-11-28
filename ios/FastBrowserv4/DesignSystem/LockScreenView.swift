import SwiftUI
import LocalAuthentication

struct LockScreenView: View {
    let biometricService: BiometricService
    var automaticallyAuthenticate: Bool = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var authenticationTask: Task<Void, Never>?
    @State private var pulseCount: Int = 0

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "bolt.shield.fill")
                .font(.system(size: 72))
                .foregroundStyle(.linearGradient(
                    colors: [Cockpit.live, Cockpit.live.opacity(0.5)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .symbolEffect(.bounce, value: pulseCount)

            VStack(spacing: 8) {
                Text("Sitch AI Browser")
                    .font(.title.bold())

                Text("Unlock to access your credentials")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                authenticate()
            } label: {
                HStack(spacing: 8) {
                    if biometricService.isAuthenticating {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: biometricIcon)
                    }
                    Text(biometricService.isAuthenticating ? "Authenticating…" : "Unlock with \(biometricService.biometricName)")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(Cockpit.live)
            .padding(.horizontal, 32)
            .disabled(biometricService.isAuthenticating)

            if let error = biometricService.authenticationError {
                Text(error)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .accessibilityLabel("Unlock unavailable. \(error)")
            }

            Spacer()
                .frame(height: 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .task {
            biometricService.checkBiometricAvailability()
            if automaticallyAuthenticate {
                if !reduceMotion { pulseCount += 1 }
                _ = await biometricService.authenticate()
            }
        }
        .onDisappear {
            authenticationTask?.cancel()
            authenticationTask = nil
            // The service cancels only this task's attempt. A disappearing old
            // lock view must not invalidate a newer authentication context.
        }
    }

    private var biometricIcon: String {
        switch biometricService.biometricType {
        case .faceID: return "faceid"
        case .touchID: return "touchid"
        case .opticID: return "opticid"
        case .none: return "lock"
        @unknown default: return "lock"
        }
    }

    private func authenticate() {
        guard !biometricService.isAuthenticating else { return }
        authenticationTask?.cancel()
        if !reduceMotion { pulseCount += 1 }
        authenticationTask = Task {
            biometricService.checkBiometricAvailability()
            _ = await biometricService.authenticate()
        }
    }
}
