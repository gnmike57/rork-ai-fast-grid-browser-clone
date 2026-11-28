import SwiftUI
import UIKit

/// A scene-scoped window covers sheets as well as the browser. The browser's
/// view hierarchy stays mounted, so locking does not discard live sessions.
struct AppLockPresentation: UIViewRepresentable {
    let biometricService: BiometricService
    let isLocked: Bool
    let isActive: Bool

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WindowAnchor {
        let anchor = WindowAnchor()
        anchor.isUserInteractionEnabled = false
        anchor.windowChanged = { [weak coordinator = context.coordinator] window in
            coordinator?.attach(to: window)
        }
        return anchor
    }

    func updateUIView(_ uiView: WindowAnchor, context: Context) {
        context.coordinator.update(service: biometricService, locked: isLocked, active: isActive)
        context.coordinator.attach(to: uiView.window)
    }

    static func dismantleUIView(_ uiView: WindowAnchor, coordinator: Coordinator) {
        uiView.windowChanged = nil
        coordinator.detach()
    }

    final class WindowAnchor: UIView {
        var windowChanged: ((UIWindow?) -> Void)?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            windowChanged?(window)
        }
    }

    final class Coordinator: NSObject {
        private weak var sourceWindow: UIWindow?
        private var shieldWindow: UIWindow?
        private var hostingController: UIHostingController<LockWindowContent>?
        private var service: BiometricService?
        private var isLocked = true
        private var isActive = false

        func update(service: BiometricService, locked: Bool, active: Bool) {
            self.service = service
            isLocked = locked
            isActive = active
            render()
        }

        func attach(to window: UIWindow?) {
            guard let window, let scene = window.windowScene else { return }
            guard sourceWindow !== window else { return }
            detach()
            sourceWindow = window
            isActive = scene.activationState == .foregroundActive
            let center = NotificationCenter.default
            center.addObserver(self, selector: #selector(willDeactivate), name: UIScene.willDeactivateNotification, object: scene)
            center.addObserver(self, selector: #selector(didActivate), name: UIScene.didActivateNotification, object: scene)
            center.addObserver(self, selector: #selector(didEnterBackground), name: UIScene.didEnterBackgroundNotification, object: scene)
            render()
        }

        @objc private func willDeactivate(_ notification: Notification) {
            // Conceal immediately, without waiting for a SwiftUI animation.
            // Authentication itself may make the scene inactive: do not lock
            // or cancel its context until an actual background transition.
            isActive = false
            render()
        }

        @objc private func didActivate(_ notification: Notification) {
            isActive = true
            isLocked = !(service?.isUnlocked ?? false)
            render()
        }

        @objc private func didEnterBackground(_ notification: Notification) {
            service?.lock()
            isLocked = true
            isActive = false
            render()
        }

        private func render() {
            guard let service, let sourceWindow, let scene = sourceWindow.windowScene else { return }
            guard isLocked || !isActive else {
                dismissShield()
                return
            }
            let content = LockWindowContent(service: service, isActive: isActive)
            if let hostingController {
                hostingController.rootView = content
                return
            }
            let host = UIHostingController(rootView: content)
            host.view.backgroundColor = .systemBackground
            host.view.accessibilityViewIsModal = true
            let window = UIWindow(windowScene: scene)
            window.windowLevel = .alert + 1
            window.rootViewController = host
            hostingController = host
            shieldWindow = window
            sourceWindow.endEditing(true)
            window.makeKeyAndVisible()
        }

        private func dismissShield() {
            let wasKey = shieldWindow?.isKeyWindow == true
            shieldWindow?.isHidden = true
            shieldWindow?.rootViewController = nil
            shieldWindow = nil
            hostingController = nil
            if wasKey { sourceWindow?.makeKey() }
        }

        func detach() {
            NotificationCenter.default.removeObserver(self)
            dismissShield()
            sourceWindow = nil
        }
    }
}

private struct LockWindowContent: View {
    let service: BiometricService
    let isActive: Bool

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            if !service.isUnlocked {
                LockScreenView(biometricService: service, automaticallyAuthenticate: isActive)
                    .allowsHitTesting(isActive)
                    .accessibilityHidden(!isActive)
            }
            if !isActive {
                Color(.systemBackground).ignoresSafeArea()
                Label("Sitch AI Browser", systemImage: "lock.shield.fill")
                    .font(.title2.bold())
                    .foregroundStyle(.secondary)
            }
        }
    }
}
