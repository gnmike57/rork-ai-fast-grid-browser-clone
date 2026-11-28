import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var biometricService = BiometricService()

    var body: some View {
        let concealed = !biometricService.isUnlocked || scenePhase != .active
        // Retain sessions, but remove concealed content from interaction and
        // accessibility. The separate lock window also covers presented sheets.
        ZStack {
            BrowserView()
                .disabled(concealed)
                .allowsHitTesting(!concealed)
                .accessibilityHidden(concealed)

            if concealed {
                Color(.systemBackground).ignoresSafeArea()
            }
        }
        .background {
            AppLockPresentation(
                biometricService: biometricService,
                isLocked: !biometricService.isUnlocked,
                isActive: scenePhase == .active
            )
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Lock only on a real background transition. `.inactive` fires
            // for Control Center / notification peeks and must not nuke
            // the session.
            if newPhase == .background {
                biometricService.lock()
            }
            // Diagnostics polling has no value while nobody can see the
            // overlay — pause it the moment the app leaves the foreground.
            WindowDiagnosticsService.shared.setAppActive(newPhase == .active)
        }
    }
}
