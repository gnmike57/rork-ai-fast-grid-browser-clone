import Foundation
import Testing
@testable import FastBrowserv4

/// Regression suite for the run cockpit: speed-math bounds, pause/freeze
/// state, site-pacing learning caps, and the cross-credential guard.
@MainActor
struct CockpitRegressionTests {

    // MARK: - Speed math stays inside watchdog bounds

    @Test
    func watchdogNeverShrinksAtAnyProfile() {
        let base = Duration.seconds(12)
        for profile in SpeedProfile.allCases {
            let effective = SpeedProfile.effectiveWatchdog(base, profile: profile)
            #expect(effective >= base, "\(profile.label) shrunk the watchdog")
        }
    }

    @Test
    func slowProfileStretchesWatchdog() {
        let base = Duration.seconds(12)
        let slow = SpeedProfile.effectiveWatchdog(base, profile: .slow)
        #expect(slow > base)
        let turbo = SpeedProfile.effectiveWatchdog(base, profile: .turbo)
        #expect(turbo == base)
    }

    @Test
    func scaledSettleStaysPositiveAndOrdered() {
        let base = 2.0
        let slow = SpeedProfile.scaledSettle(baseSeconds: base, profile: .slow)
        let normal = SpeedProfile.scaledSettle(baseSeconds: base, profile: .normal)
        let fast = SpeedProfile.scaledSettle(baseSeconds: base, profile: .fast)
        let turbo = SpeedProfile.scaledSettle(baseSeconds: base, profile: .turbo)
        #expect(slow > normal)
        #expect(normal == base)
        #expect(fast < normal)
        #expect(turbo < fast)
        #expect(turbo > 0)
    }

    @Test
    func submitGapMultiplierOrdering() {
        #expect(SpeedProfile.slow.submitGapMultiplier > 1)
        #expect(SpeedProfile.normal.submitGapMultiplier == 1)
        #expect(SpeedProfile.fast.submitGapMultiplier < 1)
        #expect(SpeedProfile.turbo.submitGapMultiplier < SpeedProfile.fast.submitGapMultiplier)
        #expect(SpeedProfile.turbo.submitGapMultiplier > 0.1)
    }

    // MARK: - Site-pacing learning caps

    @Test
    func pacingLearningCapsAtBounds() {
        // A pathological current value clamps into the learnable range.
        let fromZero = SitePacingStore.learnedEstimate(current: 0, observed: 0.01)
        #expect(fromZero >= SitePacingStore.minSettleSeconds)
        // A pathological observed value (huge) can never blow past the cap.
        let fromHuge = SitePacingStore.learnedEstimate(current: 12, observed: 10_000)
        #expect(fromHuge <= SitePacingStore.maxSettleSeconds)
        // Normal EMA math: 2 + 0.3 * (4 - 2) = 2.6
        let learned = SitePacingStore.learnedEstimate(current: 2, observed: 4)
        #expect(abs(learned - 2.6) < 0.000_1)
    }

    @Test
    func clampHelperBounds() {
        #expect(SitePacingStore.clamp(-5, 0, 1) == 0)
        #expect(SitePacingStore.clamp(0.5, 0, 1) == 0.5)
        #expect(SitePacingStore.clamp(9, 0, 1) == 1)
    }

    // MARK: - Cross-credential guard

    @Test
    func passwordListBelongsOnlyWhenIDsMatch() {
        #expect(BrowserViewModel.passwordListBelongs(to: "cred-A", listCredentialID: "cred-A"))
        #expect(!BrowserViewModel.passwordListBelongs(to: "cred-A", listCredentialID: "cred-B"))
        #expect(!BrowserViewModel.passwordListBelongs(to: "cred-A", listCredentialID: ""))
        #expect(!BrowserViewModel.passwordListBelongs(to: "", listCredentialID: "cred-A"))
    }

    // MARK: - Freeze / pause state

    @Test @MainActor
    func freezeTogglesPerWindow() {
        let controller = QuadController()
        let session = controller.sessions[0]
        #expect(!session.isRCRFrozen)
        controller.setSessionFrozen(session, true)
        #expect(session.isRCRFrozen)
        controller.setSessionFrozen(session, false)
        #expect(!session.isRCRFrozen)
    }

    @Test @MainActor
    func stopClearsFrozenWindows() {
        let controller = QuadController()
        let session = controller.sessions[0]
        controller.setSessionFrozen(session, true)
        controller.stopQuadRCR()
        #expect(!session.isRCRFrozen)
    }

    @Test
    func speedProfilePersists() {
        SpeedProfile.saved = .turbo
        #expect(SpeedProfile.saved == .turbo)
        SpeedProfile.saved = .normal
        #expect(SpeedProfile.saved == .normal)
    }

    // MARK: - Post-Response Delay & Live Status

    @Test
    func postResponseDelayClampsToValidRange() {
        #expect(SettingsKey.clampedPostResponseDelay(0.1) == 1.0)
        #expect(SettingsKey.clampedPostResponseDelay(1.0) == 1.0)
        #expect(SettingsKey.clampedPostResponseDelay(2.0) == 2.0)
        #expect(SettingsKey.clampedPostResponseDelay(3.24) == 3.0)
        #expect(SettingsKey.clampedPostResponseDelay(3.26) == 3.5)
        #expect(SettingsKey.clampedPostResponseDelay(10.0) == 10.0)
        #expect(SettingsKey.clampedPostResponseDelay(25.0) == 10.0)
    }

    @Test
    func runStatusLiveLabelsMatchSpec() {
        #expect(RunStatusStyle.waiting.liveLabel() == "Waiting for response")
        #expect(RunStatusStyle.coolingDown.liveLabel(cooldownSeconds: 3) == "Rotating in 3s")
        #expect(RunStatusStyle.coolingDown.liveLabel(cooldownSeconds: 0) == "Rotating…")
        #expect(RunStatusStyle.captchaFrozen.liveLabel() == "Captcha — frozen")
    }

    @Test
    func captchaAndSecurityChallengeDetection() {
        let payloadWithCaptcha: [String: Any] = ["hasCaptcha": true]
        let normalDecision = SuccessJudgeEngine.Decision.local(
            status: .review,
            verdict: "local",
            confidence: 0.2,
            reason: "timeout"
        )
        #expect(SuccessJudgeEngine.isCaptchaOrSecurityChallenge(
            payload: payloadWithCaptcha,
            decision: normalDecision,
            ocrCategory: nil
        ))

        let cloudflarePayload: [String: Any] = [
            "textSnippet": "Verify you are human before proceeding — Cloudflare Ray ID"
        ]
        #expect(SuccessJudgeEngine.isCaptchaOrSecurityChallenge(
            payload: cloudflarePayload,
            decision: normalDecision,
            ocrCategory: nil
        ))

        let cleanPayload: [String: Any] = ["textSnippet": "Welcome back to your dashboard"]
        #expect(!SuccessJudgeEngine.isCaptchaOrSecurityChallenge(
            payload: cleanPayload,
            decision: normalDecision,
            ocrCategory: .success
        ))
    }

    @Test
    func multiWindowSubmitStaggerGrowsWithWindowOrder() {
        let first = QuadController.submitStaggerDelaySeconds(windowIndex: 0, activeWindowCount: 8, speedProfile: .normal)
        let fourth = QuadController.submitStaggerDelaySeconds(windowIndex: 3, activeWindowCount: 8, speedProfile: .normal)
        let eighth = QuadController.submitStaggerDelaySeconds(windowIndex: 7, activeWindowCount: 8, speedProfile: .normal)
        #expect(first == 0)
        #expect(fourth > 0)
        #expect(eighth > fourth)
        #expect(eighth <= 2.4)
    }

    // MARK: - 4–12 Window Vault Distribution (Single-Site & Dual-Site)

    @Test @MainActor
    func singleSiteVaultDistributesEvenlyAcross4To12Windows() {
        let vaultItems = Array(0..<100)
        for gridSize in [WindowGridSize.four, .six, .eight, .nine, .twelve] {
            let count = gridSize.rawValue
            let slices = QuadController.roundRobinSlices(vaultItems, windowCount: count)
            #expect(slices.count == count)
            let totalAssigned = slices.reduce(0) { $0 + $1.count }
            #expect(totalAssigned == vaultItems.count)
            let counts = slices.map(\.count)
            if let minCount = counts.min(), let maxCount = counts.max() {
                #expect(maxCount - minCount <= 1, "Uneven distribution for \(count) windows: \(counts)")
            }
        }
    }

    @Test @MainActor
    func dualSiteSpreadsFullVaultEquallyTwiceAcrossWindows() {
        let controller = QuadController()
        let vaultItems = Array(0..<100)
        let urlA = URL(string: "https://site-a.example.com/login")!
        let urlB = URL(string: "https://site-b.example.com/login")!

        // Specifically verify 100 vault items on 8 windows:
        // 4 lanes × 25 = 25 credentials in every one of the 8 windows (100 on Site A + 100 on Site B).
        controller.setGridSize(.eight)
        controller.applyDualSiteTargets(urlA: urlA, urlB: urlB, pattern: .horizontal)
        #expect(controller.laneCount == 4)
        #expect(controller.enabledSessions.count == 8)

        let eightWindowLaneSlices = QuadController.roundRobinSlices(vaultItems, windowCount: controller.laneCount)
        #expect(eightWindowLaneSlices.count == 4)
        for lane in 0..<controller.laneCount {
            let slice = eightWindowLaneSlices[lane]
            #expect(slice.count == 25)
            let (sessionA, sessionB) = controller.lanePair(lane)
            #expect(sessionA.targetSiteIndex == 0)
            #expect(sessionB.targetSiteIndex == 1)
            #expect(sessionA.index != sessionB.index)
        }
        let totalSiteA = eightWindowLaneSlices.reduce(0) { $0 + $1.count }
        let totalSiteB = eightWindowLaneSlices.reduce(0) { $0 + $1.count }
        #expect(totalSiteA == 100)
        #expect(totalSiteB == 100)

        // Verify all 4–12 window grid sizes in Dual-Site mode:
        for gridSize in [WindowGridSize.four, .six, .eight, .nine, .twelve] {
            controller.setGridSize(gridSize)
            controller.applyDualSiteTargets(urlA: urlA, urlB: urlB, pattern: controller.dualSiteSplitPattern)

            let enabled = controller.enabledSessions
            let siteACount = enabled.filter { $0.targetSiteIndex == 0 }.count
            let siteBCount = enabled.filter { $0.targetSiteIndex == 1 }.count
            #expect(siteACount == siteBCount, "Grid \(gridSize.rawValue) has unequal A/B windows")
            #expect(controller.laneCount == siteACount)

            let laneSlices = QuadController.roundRobinSlices(vaultItems, windowCount: controller.laneCount)
            #expect(laneSlices.count == controller.laneCount)
            let counts = laneSlices.map(\.count)
            if let minCount = counts.min(), let maxCount = counts.max() {
                #expect(maxCount - minCount <= 1, "Grid \(gridSize.rawValue) lane slices uneven: \(counts)")
            }
            // Full vault is covered on Site A and covered again on Site B
            let coveredPerSite = laneSlices.flatMap { $0 }.sorted()
            #expect(coveredPerSite == vaultItems)
        }
    }
}
