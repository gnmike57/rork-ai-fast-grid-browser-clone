# Static quality re-audit — incomplete coverage report

> QUARANTINED HISTORICAL DRAFT — not the requested completed re-audit
>
> Correction (2026-10-27): the 73 full-read count below and derived area averages are not substantiated. Several recovery entries attest to ranges whose displayed contents were truncated. The earlier supported checkpoint was 40 full-read assessments, not complete project coverage. The retained tables, confirmation ledger, and assessment artifacts are historical drafts, not verified grades. Stage 1 changes the app after this source snapshot; no old score applies automatically to the revised files. Do not rerun the dated reconciler against changed source or publish these averages as current quality.

This is a reproducible coverage/evidence checkpoint, not a completed whole-project grade. The earlier approximately 86/100 and earlier area averages remain provisional and are not validated by this report.

## Scope and reconciled coverage

- 145 inventory entries; 142 grade candidates; 3 explicit exclusions.
- 134 Swift files including generated configuration; 32,327 newline characters and 32,328 logical lines.
- Correction to earlier inventory claim: exact enumeration finds 134 Swift files, not 135; consequently the inventory is 145 entries and 142 candidates, not the tentative 146/143. No file was removed to change those totals.
- excluded: 3.
- full-read-assessed: 73.
- partial-unfinalized: 2.
- pending: 17.
- saved-assessment-full-read-confirmation-pending: 46.
- task-reported-full-read-unfinalized: 4.
- Count reconciliation: `ios/FastBrowserv4/Features/Vault/VaultViewModel.swift` lacks a terminal newline; 179 newline characters, 180 logical lines.

Saved assessments are preserved as drafts wherever read output was truncated. Only the explicit read-confirmations.json allowlist and fully reconciled recovered ranges can authorize a published score; legacy batch flags and coverage-note claims cannot. A range ledger records reviewer attestations, not automated proof of comprehension. Unconfirmed scores remain withheld; confirmed subsets are not a whole-project sample.

## Method and confidence

- C correctness 30; S safety/privacy/failure handling 20; M maintainability 15; R resources/responsiveness 15; P platform fit/clarity 10; V meaningful verification 10.
- Score = 100 × earned applicable points ÷ applicable maximum. N/A categories are omitted, not awarded free points; denominator is printed for every graded entry.
- Prior values are the available provisional grades. Unknown previous scores remain unknown; no delta is fabricated from an area average.
- Numeric points are reviewer judgments tied to stated responsibilities and deductions, not measured defect probabilities. Static risks are distinguished from demonstrated code paths; all runtime outcomes remain untested.
- No credit for comments, short files, lack of warning markers or launch-only tests. Test-source review measures assertion meaning; it is not a passing result.
- The audit generator checks file resolution, duplicates, score bounds, hashes and arithmetic only. It does not build, run or test the app.

## Priority findings

See [findings.md](findings.md) for the numbered findings, evidence chains, confidence, counterexamples and limits. A score average must not dilute high-priority authentication, secret handling, origin binding or persistence failures.

## Area averages and overall grade

An area average is withheld unless every candidate in that area has a confirmed complete assessment. No subset average is substituted.

- **App root: 77.5/100** — 2/2 fully assessed.
- **Automation: WITHHELD** — 4/12 fully assessed.
- **Browsing: WITHHELD** — 13/20 fully assessed.
- **Cards: WITHHELD** — 2/11 fully assessed.
- **Configuration/resources: WITHHELD** — 0/9 fully assessed.
- **Core: WITHHELD** — 0/3 fully assessed.
- **DesignSystem: 80.7/100** — 6/6 fully assessed.
- **Runs: 74.5/100** — 14/14 fully assessed.
- **Settings: 80.8/100** — 4/4 fully assessed.
- **UI tests: WITHHELD** — 0/2 fully assessed.
- **Unit tests: WITHHELD** — 3/15 fully assessed.
- **Vault: WITHHELD** — 8/13 fully assessed.
- **Windows: WITHHELD** — 17/31 fully assessed.

**Overall grade: WITHHELD.** Equal-weight arithmetic mean of normalized per-file scores, only after every candidate is fully assessed. Not line-weighted; critical risks remain separate gates.

## Explicit exclusions

- `ios/FastBrowserv4/Config.swift` — Generated environment material; counted in source inventory, not quality average; no values reproduced.
- `ios/FastBrowserv4/Assets.xcassets/AppIcon.appiconset/icon.png` — Binary artwork; descriptor reviewed separately; pixels/design/dimensions excluded from code quality.
- `PLAN.md` — Historical product planning document, not executable source or build/security configuration.
- Third-party dependencies and build outputs (none inventoried)
- .rork managed state/history/skills (outside code-config scope; never edited by generator)
- Audit artifacts/scripts themselves (review deliverables, not app code)

## One entry per grade candidate

### `.gitignore`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 4 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Lines 1–3 exclude dependency, dotenv and Expo transient material.
- Recorded deductions/risks (unfinalized): C−8/S−8: existing line 4 ignores the entire .rork state tree for new untracked files; already tracked history is unaffected, and actual managed sync may force-track files. M−3: broad platform-agnostic patterns. P−2: missing distinction between project state and caches. V−3: patterns inspected but no end-to-end sync demonstration. R is not applicable to ignore rules. The audit does not modify this file.

### `ios/.gitignore`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 34 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Excludes build output, derived state and generated Config.swift (14–19,34), preventing accidental secret-bearing generated-source commits.
- Recorded deductions/risks (unfinalized): C−6: ignores Package.resolved (24), a reproducibility risk if packages are later added; currently none declared. S−6: existing nested .rork ignore rule (32) is overbroad for state. M−3/P−2: extensive unrelated React Native exclusions obscure actual Swift policy (1–12). V−3: evaluated as text only, no managed-sync claim. R not applicable. No ignores were changed.

### `ios/FastBrowserv4.xcodeproj/project.pbxproj`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 592 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Synchronized app/test groups, target dependencies, hosted TEST_HOST, Swift 6/MainActor isolation, matching Debug/Release bundle IDs, Face ID description, and generated Info.plist are coherent (32–47,120–165,399–506).
- Recorded deductions/risks (unfinalized): C−2/M−2: duplicated settings must remain in sync; SDK compatibility and final generated plist are not established statically. S−2: privacy-manifest/API declaration readiness still needs a complete usage classification; absence is a review gap, not a proven rejection. P−1: iOS 26-only reach is an explicit compatibility constraint, not an error. V−3: no current build/archive verification by request. R not applicable to this declarative configuration. Empty development team is managed signing, not automatically broken signing.

### `ios/FastBrowserv4.xcodeproj/project.xcworkspace/contents.xcworkspacedata`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 7 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Lines 2–6 correctly reference the containing project with self:, without external paths or dependencies.
- Recorded deductions/risks (unfinalized): V−2: reference exists and XML inspected, but Xcode resolution not executed. R not applicable. No unnecessary configuration demanded just to lower a small file's grade.

### `ios/FastBrowserv4.xcodeproj/xcshareddata/xcschemes/FastBrowserv4.xcscheme`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 99 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: All app/test target references match project identifiers; both suites enabled; Debug for tests and Release for archive/profile (14–49,75–97).
- Recorded deductions/risks (unfinalized): C−1/M−1: auto-created test plan leaves configuration implicit (29). S−2: parallel testable (33) plus shared UserDefaults/singletons in tests creates an isolation review risk, not a proven race. V−3: no explicit coverage, sanitizer, deterministic test plan or execution evidence here. R not applicable; no penalty for lacking app logic.

### `ios/FastBrowserv4/Assets.xcassets/AccentColor.colorset/Contents.json`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 11 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Standard universal colorset metadata and format version.
- Recorded deductions/risks (unfinalized): C−5/P−2: universal color has no components/color definition (2–5) despite project naming AccentColor as global accent; actual system fallback is untested, not asserted to fail compilation. M−1: implicit fallback instead of deliberate value. V−3: compiler/appearance not verified. S and R not applicable.

### `ios/FastBrowserv4/Assets.xcassets/AppIcon.appiconset/Contents.json`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 14 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Explicit universal iOS 1024x1024 entry references existing icon.png (2–8), matching the configured AppIcon name.
- Recorded deductions/risks (unfinalized): V−3: source descriptor and file existence inspected; image pixels, opacity, actual dimensions and compiled asset acceptance excluded/unverified. S and R not applicable. No artistic grade assigned to excluded image content.

### `ios/FastBrowserv4/Assets.xcassets/Contents.json`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 6 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Valid standard catalog metadata with author/version (2–5); no runtime behavior or external dependency.
- Recorded deductions/risks (unfinalized): V−2: structure inspected, asset compiler not run. S and R not applicable to this metadata-only descriptor; normalized score uses only applicable weights.

### `ios/FastBrowserv4/ContentView.swift`

- Coverage: **full-read-assessed**; 33 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **75.0/100**. Applicable maximum: 100; C 25/30, S 12/20, M 14/15, R 15/15, P 8/10, V 1/10.
- Strengths: Lines 11–18 preserve the browser hierarchy behind an opaque lock view; 28–30 pause diagnostic polling outside the active scene.
- Deductions and revision basis: C−5/S−8: lock transition has no coordination with pending authentication completion (21–26; BiometricService 34–48), a stale-completion risk; it deliberately keeps runs mounted, so this is not a guarantee of stopping sensitive work. P−2: no explicit accessibility hiding of the browser underneath the lock (11–18), requiring device verification. M−1: lock policy coupled to root composition. V−9: no meaningful lock lifecycle assertion in inspected UI tests. Inactive-screen exposure and sheet ordering are untested risks, not demonstrated leaks.

### `ios/FastBrowserv4/Core/JavaScriptInjectionService+FollowLeader.swift`

- Coverage: **task-reported-full-read-unfinalized**; 1134 logical lines.
- Previous score: 85/100 (provisional).
- Revised score: **WITHHELD**. Research task reported full 1–1134 read; output truncated. Recorder metadata and session storage restore ranges independently inspected. No final whole-file score.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Core/JavaScriptInjectionService+InstantFill.swift`

- Coverage: **task-reported-full-read-unfinalized**; 552 logical lines.
- Previous score: 86/100 (provisional).
- Revised score: **WITHHELD**. Research task reported full 1–552 read; output truncated. No final score.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Core/JavaScriptInjectionService.swift`

- Coverage: **task-reported-full-read-unfinalized**; 1196 logical lines.
- Previous score: 81/100 (provisional).
- Revised score: **WITHHELD**. Research task reported full 1–1196 read; output truncated. Selected findings retained but not full assessment. No final score.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/DesignSystem/ActionDock.swift`

- Coverage: **full-read-assessed**; 153 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **77.0/100**. Applicable maximum: 100; C 26/30, S 18/20, M 13/15, R 12/15, P 7/10, V 1/10.
- Strengths: Separates destructive actions from Run/Card, 52-point button frames, accessible run labels, primary-action Menu and persistent armed indicator (77–98,138–150).
- Deductions and revision basis: C−4: runProgress fed directly into trim without local clamp (58); multiple pulse reset Tasks can reset a newer press prematurely (99–104). S−2: card accessibility label promises every window independent of actual mode/target policy (97). M−2: state reset timing embedded in view. R−3: repeatForever glow and unretained per-press Tasks. P−3: no Reduce Motion branch; ring progress has no accessibilityValue; small fixed badge type. V−9: no inspected direct control, accessibility or repeated-press assertions. Actual wrong grid progress belongs to caller, not solely this component.

### `ios/FastBrowserv4/DesignSystem/CockpitTabBar.swift`

- Coverage: **full-read-assessed**; 133 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **83.0/100**. Applicable maximum: 100; C 28/30, S 20/20, M 14/15, R 14/15, P 6/10, V 1/10.
- Strengths: Closed destinations, explicit selected traits and hints, stable selection binding, badge cap and native Buttons (9–65,87–131).
- Deductions and revision basis: C−2: accessible label is only tab.title, so unread count is not explicitly conveyed (102–110,129). M−1: separate custom navigation duplicates native tab semantics. R−1: selection bounce/spring lack motion preference branch. P−4: fixed 9/10-point badge/title fonts and 46-point item height limit Dynamic Type (104,115,119); no native tab grouping semantics. V−9: no inspected selection restoration, VoiceOver, large-text or badge assertions. No missing networking/security responsibilities invented for navigation UI.

### `ios/FastBrowserv4/DesignSystem/CockpitTheme.swift`

- Coverage: **full-read-assessed**; 200 logical lines.
- Previous score: 93/100 (provisional).
- Revised static score: **83.0/100**; change -10.0. Applicable maximum: 100; C 28/30, S 20/20, M 14/15, R 13/15, P 7/10, V 1/10.
- Strengths: Central semantic palette, spacing/radius vocabulary, semantic title/body font styles and shared SwiftUI surface modifiers; app deployment target supports glass APIs (15–179).
- Deductions and revision basis: C−2: Capsuleish inset path retains original corner radius instead of adjusting radius with inset (191–198), a subtle border-geometry risk. M−1: claims every spacing/color choice resolves here overstate actual callers' literals. R−2: combined glass, clip, overlays and shadow per surface need rendering measurement (138–171). P−3: chip/metric fonts are fixed 11/12 points (127–129), no high-contrast or reduced-transparency adaptation in tokens. V−9: no color contrast, shape geometry or accessibility rendering assertions inspected. Revised below 93 for platform adaptability/verification, not aesthetic taste or comment quantity.

### `ios/FastBrowserv4/DesignSystem/LockScreenView.swift`

- Coverage: **full-read-assessed**; 91 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **78.0/100**. Applicable maximum: 100; C 26/30, S 15/20, M 14/15, R 14/15, P 8/10, V 1/10.
- Strengths: Lines 34–54 disable repeated button presses while authenticating and expose a retry message; 60–65 provide a full-size native cover and availability check.
- Deductions and revision basis: C−4/S−5: unstructured authentication Task is neither retained nor invalidated on disappearance/background (78–89); underlying stale-auth race is owned primarily by BiometricService. R−1: task may outlive screen. P−2: all failures collapse into one retry instruction (50–54). M−1: availability and prompting are implicit in appearance. V−9: inspected UI suite never exercises this screen's states.

### `ios/FastBrowserv4/DesignSystem/SwipeToHide.swift`

- Coverage: **full-read-assessed**; 132 logical lines.
- Previous score: 90/100 (provisional).
- Revised static score: **77.0/100**; change -13.0. Applicable maximum: 100; C 24/30, S 18/20, M 14/15, R 14/15, P 6/10, V 1/10.
- Strengths: Shared threshold/direction logic, directional movement only, explicit edit lock and labelled native restore Button (53–100).
- Deductions and revision basis: C−6: if isLocked becomes true mid-drag, onEnded returns without resetting drag (64–71); no gesture cancellation reset/onChange exists. S−2: touch arbitration with child controls needs verification; no confirmed lost-input event. M−1: transient drag uses retained State rather than auto-reset gesture state. R−1: motion always animates. P−4: grabber hit height is only 21 points (109–110), chevron also has no 44-point minimum; no accessible hide action, only restore. V−9: no meaningful gesture/lock-transition assertions inspected. Revised down for actual state-path and usability gaps, not code length.

### `ios/FastBrowserv4/DesignSystem/ToastView.swift`

- Coverage: **full-read-assessed**; 14 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **86.0/100**. Applicable maximum: 100; C 29/30, S 20/20, M 14/15, R 15/15, P 7/10, V 1/10.
- Strengths: Native semantic Text and padding, supplied message without internal storage/timers; presentation-only scope (4–12).
- Deductions and revision basis: C−1: no explicit long-message presentation constraints; layout depends on caller. M−1: surface literal differs from shared floating treatment. P−3: no live-region/announcement behavior here or in inspected showToast caller; fixed white text on glass requires contrast verification over pages. V−9: existing toast timing test addresses view-model timers, not this rendering or accessibility. No penalties for lacking persistence, cancellation or authentication it does not own.

### `ios/FastBrowserv4/FastBrowserv4App.swift`

- Coverage: **full-read-assessed**; 23 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **80.0/100**. Applicable maximum: 100; C 25/30, S 14/20, M 14/15, R 15/15, P 10/10, V 2/10.
- Strengths: Lines 7–21 use the native scene and a single declarative container for all ten persisted models.
- Deductions and revision basis: C−5/S−6: container creation has no app-owned recovery or migration-error presentation (10–21); actual launch failure is untested. M−1: schema ownership is implicit in the root declaration. V−8: inspected UI tests launch but do not assert container readiness or recovery. No deduction merely for being a small entry point.

### `ios/FastBrowserv4/Features/Automation/AIProviderConfig.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 51 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Lines 12–31 separate API keys from provider metadata; 39–49 establish deterministic defaults and a unique identity.
- Recorded deductions/risks (unfinalized): C−3/S−2: base URL, keyCount and rotationIndex remain freely mutable without invariant validation (17,24,27), relevant to EditAIProviderView's direct bindings and slot rewrite. M−1/P−1: connection-result presentation is stored as a free-form string plus independent flag (30–31). V−8: inspected AI tests do not exercise persistence or invalid provider metadata. A model need not own networking; no networking penalty is applied here.

### `ios/FastBrowserv4/Features/Automation/AIRepairEvent.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 44 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Unique identity and timestamp/kind indexes, explicit human-readable audit fields without API-key properties. Complete read 1–44 plus IntelligenceCenter log writer 511–521.
- Recorded deductions/risks (unfinalized): C−5: succeeded is nonoptional Bool despite nil/unknown comment (24–25); event kind/brain/session are unchecked strings, domain not normalized. S−4: arbitrary model-generated summaries can preserve sensitive page-derived text, no redaction/retention contract. M−2/P−2: cannot distinguish not-attempted from failed; no typed outcomes. V−9: no inspected event persistence/unknown-state/redaction assertions. No claim the model itself causes remote transfer.

### `ios/FastBrowserv4/Features/Automation/AddAIProviderView.swift`

- Coverage: **full-read-assessed**; 174 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **58.0/100**. Applicable maximum: 100; C 18/30, S 10/20, M 11/15, R 11/15, P 7/10, V 1/10.
- Strengths: Secure key entry, native form and visible asynchronous Test state; secrets go to Keychain rather than provider model. Complete read 1–174.
- Deductions and revision basis: C−12/S−10: successful test stays valid after URL/model/key edits; test completion is not bound to current fields (58–79,127–140), so Save can persist an untested tuple. save inserts and marks lastTestOK even if first-key storage fails and ignores model save (164–172). M−4: client and persistence orchestration in view; success inferred from English string prefix. R−4: unretained concurrent Fetch Models tasks can overwrite newer selection, no busy/failure state (143–154). P−3: preset compatibility and HTTP LAN reachability unverified; no unsupported-provider guidance. V−9: no edit-after-test, late-response or secure/model failure assertions. F10 extension; no provider connection attempted.

### `ios/FastBrowserv4/Features/Automation/AutomationView.swift`

- Coverage: **full-read-assessed**; 536 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **59.0/100**. Applicable maximum: 100; C 21/30, S 10/20, M 10/15, R 10/15, P 7/10, V 1/10.
- Strengths: Native segmented organization, real feature controls, bounded visible log entries, confirmation before clearing activity/parked state and controller-mediated strict-mode setting. Complete read 1–220,221–450,451–536.
- Deductions and revision basis: C−9: raw UserDefaults bindings/readbacks lack observation invalidation for routine status chips (288–296), a stale UI risk; log icons/colors ignore succeeded. S−10: promises fully local routing (363) and never-send field contents (327), contradicted by F19/F20; provider deletion ignores key/model errors (501–508). M−5: 536-line view duplicates most IntelligenceSettingsView policy, persistence and status UI. R−5: full event query despite displaying 20; synchronous provider purge and unretained bulk clear. P−3: raw mode chip does not mean Follow Leader is enabled; no accessible expanded state; no EditButton for provider reorder in this screen. V−9: no actual toggle refresh, routing/privacy or failure UI assertions. Disclosure defects are source-confirmed; rendering not executed.

### `ios/FastBrowserv4/Features/Automation/EditAIProviderView.swift`

- Coverage: **full-read-assessed**; 206 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **55.0/100**. Applicable maximum: 100; C 17/30, S 8/20, M 11/15, R 10/15, P 8/10, V 1/10.
- Strengths: Lines 40–63 mask existing keys and use secure input; 131–144 confirm whole-provider deletion; model fetch and connection test expose progress.
- Deductions and revision basis: C−13/S−12: deleteKeys reads fallible survivors, deletes all slots, ignores rewrite failures and sets a success-shaped count anyway (156–171); provider deletion also ignores purge/save results (137–141). R−5: synchronous Keychain reads occur in body/disabled checks (40–42,80,111,147–153), and Tasks outlive edited endpoints (174–199). M−4: persistence and Keychain choreography live in the view. P−2: failed Add returns silently (58). V−9: no failure-injection/UI assertions in inspected tests. See F10.

### `ios/FastBrowserv4/Features/Automation/FillHealerEngine.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 364 logical lines.
- Previous score: 89/100 (provisional).
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Lines 208–229 bound retries and decline captcha/lockout pages; 281–300 probe AI selectors before filling; 312–317 check that fields are populated.
- Recorded deductions/risks (unfinalized): C−12/S−11: no document/origin/attempt revalidation across outline, AI response, probe and refill awaits (212–311), traced through both runner callers; passProbeOK accepts any text input containing 'pass' (150–159), and submitProbeOK accepts any nonempty tag rather than proving clickability (163–166). M−3: shared budget and persistence mix with execution. R−4: awaited page/AI work has no local cancellation gate. P−2: success-shaped persistence ignores save failure (335–362). V−6: AIFeaturesTests 216–227 resets an empty budget twice; it does not test exhaustion or navigation during repair. Revised downward for F2, not for comment density.

### `ios/FastBrowserv4/Features/Automation/IntelligenceCenter.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 556 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Explicit routing order, cooldowns, finite per-call budgets, bounded JSON retry, separated secret lookup and unavailable Apple Cloud reporting under inactive compile guard; useful pure routing/JSON tests (AIFeaturesTests 162–211). Complete read 1–220,221–435,436–556.
- Recorded deductions/risks (unfinalized): C−14/S−14: on-device preference still falls back to cloud (207–225), contradicting fully-local UI promise F19. Privacy comment is a caller convention, not data enforcement. BYOK uses live provider.keyCount after await; deleting last key while request is pending makes modulo zero reachable (444–464; editor169), unexecuted interleaving. Broad catches swallow cancellation and continue other brains. M−5: singleton couples defaults, models, network, platform AI, JSON, logs and timeout semantics. R−7: task-group cancellation waits for children, so noncooperative operations are not hard-bounded by advertised timer (316–327); repeated model fetch/sync key lookups and unbounded log/cooldown storage. P−4: available means nonempty config, not reachable; iOS26 on-device drops image while caller can label verdict vision. V−6: no async cancellation, local-only, reentrant deletion or actual provider assertions. Build-guarded Apple APIs not certified; Config values remain excluded.

### `ios/FastBrowserv4/Features/Automation/IntelligenceSettingsView.swift`

- Coverage: **full-read-assessed**; 292 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **61.0/100**. Applicable maximum: 100; C 22/30, S 10/20, M 11/15, R 10/15, P 7/10, V 1/10.
- Strengths: Native observable settings for healer/mode/image consent, EditButton provider ordering and confirmations before clearing logs/parked sessions. Complete read 1–220,221–292.
- Deductions and revision basis: C−8: availability/hasUsableKeys metadata is presented as readiness without endpoint check; log list only displays 20 while footer says every event, and icon ignores success. S−10: fully local promise at78 contradicts fallback (F19); screenshot/password guarantees at49,221–225 exceed unredacted pipeline (F20). Key deletion/save failures ignored (257–264). M−4: duplicate of AutomationView with divergent bindings/controls. R−5: unbounded log query, synchronous key purge and row-by-row bulk deletion; unretained parked-clear Task. P−3: no actionable persistence error or clear progress; arbitrary index assumptions in deletion. V−9: no interaction/failure or local-only contract assertions inspected.

### `ios/FastBrowserv4/Features/Automation/LLMKeyVault.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 86 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Lines 21–28 use a separate Keychain namespace and device-only unlocked accessibility; 75–84 mask display values.
- Recorded deductions/risks (unfinalized): C−9/S−8: deleteAllKeys only visits slots 0..<32 and discards all delete errors (53–62), while EditAIProviderView 57–63 allows unlimited additions; read errors collapse to nil (45–48). M−3: numeric slot topology is duplicated outside the service. R−3: 32 synchronous deletion calls regardless of actual count. P−1: deleteKey treats not-found differently from credential/card deletion (66–72). V−9: no injected Security failure assertions inspected. Update→Add after every update failure (30–34) loses error fidelity; it is not evidence that an existing key gets overwritten on failure. See F10.

### `ios/FastBrowserv4/Features/Automation/OpenAIChatClient.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 204 logical lines.
- Previous score: 88/100 (provisional).
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Lines 6–44 sanitize HTTP failures; request construction uses encoded DTOs, a 30-second request timeout and a token limit (58–60,132–141).
- Recorded deductions/risks (unfinalized): C−7: chat and model-list endpoints normalize differently (63–75 versus 187–190); empty content is reported as badResponse despite a separate emptyContent case. S−5: caller cancellation is converted into rotatable unreachable (145–149,25–29); raw JSON decoding errors are not consistently converted to the declared error contract (154). R−4: response/image memory is not bounded locally (122–126,146). M−2/P−2: Test says one token but uses the shared 300-token request (164–168). V−8: no HTTP stub or cancellation assertion in inspected AI tests. HTTP acceptance is a policy risk, NOT proof of plaintext network transmission: project configuration has no inspected ATS exception. Revised downward for contract and cancellation gaps.

### `ios/FastBrowserv4/Features/Automation/PageRoutine.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 139 logical lines.
- Previous score: 90/100 (provisional).
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: One typed catalogue links readable explanations to actual shared defaults and explicit core-feature controls; useful centralized disclosure surface. Complete read 1–139.
- Recorded deductions/risks (unfinalized): C−12/S−12: claims all keystrokes copied exactly (70) despite sensitive per-key suppression; card embedded-frame promise (79) omits cross-origin limits; 'passwords are never in the picture' (106) has no redaction guarantee (F20). 'Always' pacing bound (124) excludes malformed persisted estimates. M−4: prose and defaults manually duplicated from implementation. P−4: 'everything' omits injected tracking/content-rule/cookie-banner behaviors; never-submits wording does not distinguish app clicks from page input-handler side effects. V−9: no inspected catalogue-to-runtime contract assertions. Revised far below 90 because disclosure accuracy is this file's main responsibility, not because it is static copy.

### `ios/FastBrowserv4/Features/Automation/SuccessJudgeEngine.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 504 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Prioritizes local lock/captcha signals, opt-in image predicate, bounded OCR prompt text and conservative review fallback on unavailable AI; pure classification/threshold/consent assertions exist. Complete read 1–230,231–445,446–504.
- Recorded deductions/risks (unfinalized): C−11: applyAI accepts failed/disabled regardless of low confidence and inflates reported confidence (332–352), contradicting low-confidence review promise. Homepage/OTP presence is heuristic, not authenticated-session proof (151–165). S−12: full URL, OCR and optional unredacted JPEG flow to AI (449–465); ordinary text/image can contain visible secrets despite never-password claims (F20). No cancellation/consent/mode recheck after awaits. M−4: DTOs, policy, OCR, networking and logs share one service. R−5: JPEG encoding on MainActor with no size budget (444–447); OCR cancellation unresolved. P−3: usedVision inferred from attached JPEG rather than actual brain support (471). V−5: synthetic tests omit tainted data, low-confidence negative decisions, runtime image handling and stopped-run callbacks. No actual external upload performed.

### `ios/FastBrowserv4/Features/Browsing/Bookmark.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 21 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Explicit model fields, domain index and fresh identity; storage responsibility is separate from view/navigation. Complete read 1–21 plus writer BrowserViewModel 1315–1349.
- Recorded deductions/risks (unfinalized): C−4: independent URL/domain can disagree; neither id nor URL has a uniqueness constraint, and writer always inserts, so repeated bookmarking creates duplicate rows. S−3: full URLs may retain sensitive query values; no model sanitation contract. M−1/P−1: lowercase-only domain policy is weaker than shared canonicalizer. V−8: searched tests register model but do not assert actual bookmark persistence/duplicates. No penalty for model not owning UI or networking.

### `ios/FastBrowserv4/Features/Browsing/BookmarksView.swift`

- Coverage: **full-read-assessed**; 55 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **78.0/100**. Applicable maximum: 100; C 26/30, S 16/20, M 14/15, R 13/15, P 8/10, V 1/10.
- Strengths: Native List/buttons, visible empty state and semantic fonts; uses shared navigation rather than a second resolver (11–53). Complete read 1–55.
- Deductions and revision basis: C−4/S−4: delete relies on autosave without failure feedback (35–38), and selecting always dismisses regardless of navigation acceptance. M−1: persistence action embedded in presentation. R−2: unbounded query, no paging/search for large collections (8). P−2: empty title has no domain/title fallback and no restored/undo deletion feedback. V−9: no inspected interaction/delete-failure assertions. Autosave may persist normally; lack of explicit save is not proof it never saves.

### `ios/FastBrowserv4/Features/Browsing/BrowserTab.swift`

- Coverage: **full-read-assessed**; 74 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **83.0/100**. Applicable maximum: 100; C 26/30, S 17/20, M 14/15, R 13/15, P 9/10, V 4/10.
- Strengths: Random per-tab store identity, deterministic domain stripping, fresh-store generation bump; VaultSortTests asserts three normalization cases (34–49,58–62).
- Deductions and revision basis: C−4: snapshot callback lacks tab/store generation check, allowing an old capture to replace the thumbnail after adoption/navigation (64–71). S−3: snapshot may retain sensitive page content and is not cleared in adoptFreshStore. M−1: public storeID and view generation can be changed independently. R−2: strong webView ownership relies on wrapper teardown to break bridge cycle. P−1: capture failure silently discards prior snapshot. V−6: domain tests do not cover store adoption, snapshot ordering or cleanup. Lifecycle/retention impact unexecuted.

### `ios/FastBrowserv4/Features/Browsing/BrowserView+Page.swift`

- Coverage: **full-read-assessed**; 268 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **69.0/100**. Applicable maximum: 100; C 23/30, S 15/20, M 12/15, R 12/15, P 6/10, V 1/10.
- Strengths: Shared page composition correctly prioritizes replay/grid/single and stable view generation IDs; progress follows focused/replay source, editing disables run navigation, and pull-tab reserves 44-point height. Complete read 1–230,231–268.
- Deductions and revision basis: C−7: both address bars use currentPageURL for lock color and global loading status, not specifically Site B (73–75,135); a single isURLBarEditing flag is independently assigned by two focus observers (99–100), creating handoff ordering risk. S−5: lock glyph remains even on non-HTTPS and is merely colored; it does not establish certificate trust. M−3: field focus, navigation and diagnostics composition coupled. R−3: broad spring animations ignore Reduce Motion. P−4: unlabeled pull-tab/clear/menu icon controls, 32-point menu; load failure overlay only exists for normal single-tab branch, not replay (215–247). V−9: no address-focus, second-site status, replay-failure or accessibility UI assertions. Risks are static, no rendered defect claimed.

### `ios/FastBrowserv4/Features/Browsing/BrowserView+RunOverlays.swift`

- Coverage: **full-read-assessed**; 194 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **75.0/100**. Applicable maximum: 100; C 25/30, S 17/20, M 12/15, R 12/15, P 7/10, V 2/10.
- Strengths: Correctly aggregates all dual lanes, connects real pause/skip/retry/freeze callbacks, caps expanded large-grid scroll height and reuses status components. Complete read 1–194.
- Deductions and revision basis: C−5: detail stack walks activeSessions including disabled dual center rather than enabledSessions (149), while summary freeze menu excludes it (109); disabled/stale rows may be misleading. Per-lane color uses raw runStyle rather than pause/freeze displayStatus (78–79). S−3: presentation paused/frozen is not evidence side effects ceased (F16). M−3: lane lookup/indices and presentation policy entangled. R−3: repeated queue snapshots/aggregation during observation updates; four-window details uncapped height (89–90). P−3: parent onTapGesture for expansion lacks an explicit accessible expand Button and can compete with child controls (117–121); narrow layouts unverified. V−8: pure progress helpers in tests do not exercise overlays/control wiring.

### `ios/FastBrowserv4/Features/Browsing/BrowserView.swift`

- Coverage: **full-read-assessed**; 612 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **67.0/100**. Applicable maximum: 100; C 22/30, S 14/20, M 11/15, R 12/15, P 7/10, V 1/10.
- Strengths: Preserves mounted browsing state across destinations, persists layout on inactive transitions, confirms Burn, handles session file completions through the model, and gives shared navigation correct replay/grid precedence (32–142,576–603). Native menus and accessible-sized layout selector.
- Deductions and revision basis: C−8: ActionDock receives single-run state/progress even in grid mode (275–281,342–345), although isAnyRCRRunning exists (572–574); Site Settings targets activeTab.domain rather than focused/replay domain (551–554). S−6: overlay-only destination switching does not explicitly hide or disable underlying browser accessibility; session transfer and auto-fill promises depend on F12/F18. M−4: 612-line shell mixes lifecycle, navigation, menus and presentation policy with stale unused drag/pressed state. R−3: all live browsing remains mounted by design, including offscreen destinations, with no visibility-based suspension; animation lacks Reduce Motion handling. P−3: icon-only layout selector has no explicit accessibility label; nested NavigationStacks possible for self-wrapping sheets. V−9: searched tests do not exercise this view, grid dock state or focused-site settings. Presentation risks were not rendered or executed.

### `ios/FastBrowserv4/Features/Browsing/BrowserViewModel.swift`

- Coverage: **task-reported-full-read-unfinalized**; 2734 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Research task reported full 1–2734 read; only selected findings and subsequent bounded caller reads retained. No final score; full evidence reconciliation needed.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Browsing/BrowsingHistoryEntry.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 21 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Date/domain indexes fit display queries; explicit visited time and random identity, with seven-day pruning in writer (BrowserViewModel 1286–1312). Complete read 1–21.
- Recorded deductions/risks (unfinalized): C−3: URL/domain agreement is not enforced and id is not uniquely constrained (8–18). S−4: full URLs/titles can contain sensitive values; pruning only on a new visit is not guaranteed seven-day expiry. M−1/P−1: normalization lowercases only, separate from shared host policy. V−8: model registration in tests is not round-trip/retention verification. Retention scheduling belongs to caller; no assertion of an observed leak.

### `ios/FastBrowserv4/Features/Browsing/DNSPrewarmService.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 35 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Caller explicitly opts in via dnsPrewarmEnabled (BrowserView 101–102); at most ten low-priority HEAD requests with three-second per-request timeout (21–32). Complete read 1–35.
- Recorded deductions/risks (unfinalized): C−6: named DNS prewarm actually performs HTTPS HEAD using URLSession.shared, not evidence of warming WebKit's separate connection cache. S−7: contacts history-derived hosts even without opening them; caller disclosure helps, but requests use shared session state and are not cancellable after opt-out. M−3: no injectable session, clock or fetch dependency. R−6: fetches/sorts every history row to pick ten hosts; no dedup of overlapping calls or retained task cancellation (10–32). P−3: networking effect differs from mere DNS resolution, benefit unmeasured. V−9: no request/consent/cancellation assertions inspected. No request sent by this audit.

### `ios/FastBrowserv4/Features/Browsing/HistoryView.swift`

- Coverage: **full-read-assessed**; 86 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **69.0/100**. Applicable maximum: 100; C 24/30, S 14/20, M 12/15, R 10/15, P 8/10, V 1/10.
- Strengths: Native grouped list/search, locale-aware date formatting and disabled empty Clear action; routes through browser navigation. Complete read 1–86 plus history writer 1286–1312.
- Deductions and revision basis: C−6: empty-search result has no empty state (61); Clear only deletes current queried rows, without cancelling pending history writes from the debounced writer, so late visits can reappear. S−6: bulk deletion lacks confirmation/undo and actionable save failure (73–85). M−3: fetch/filter/group/delete coupled in view. R−5: full-history fetch and formatting/grouping repeated during body/search; one deletion per row. P−2: empty-title row fallback missing; no clear-in-progress/result state. V−9: no clear-with-pending-write, grouping or interaction assertions inspected. No timing race was executed.

### `ios/FastBrowserv4/Features/Browsing/LoadFailedOverlay.swift`

- Coverage: **full-read-assessed**; 25 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **82.5/100**. Applicable maximum: 80; C 28/30, S N/A, M 14/15, R 15/15, P 8/10, V 1/10.
- Strengths: Injected retry callback and native Button cover all displayed content; no hidden network/storage logic. Complete read 1–25; caller BrowserView+Page 238–246.
- Deductions and revision basis: C−2: no retry-in-progress/disabled state; repeated presses depend on caller. M−1: one generic message collapses distinct failure causes. P−2: compact fixed 9-point text and no explicit size floor; source comment says tap anywhere although actual target is its content, not entire page. V−9: no interaction/error-accessibility assertions. S not applicable to this stateless, non-sensitive presentation adapter; no free safety points awarded.

### `ios/FastBrowserv4/Features/Browsing/PageSettleService.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 51 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Central burn/normal timing, safe parse fallback and shared helper; WindowLayoutTests 279–283 directly asserts valid/invalid JSON parsing. Complete read 1–51.
- Recorded deductions/risks (unfinalized): C−8/S−6: loop ignores cancellation and swallowed sleep errors (43–48), so a cancelled Task can keep polling quickly; timeout uses wall clock and cannot bound a suspended evaluateJavaScript call. No origin/navigation binding. M−2: no injectable clock/page adapter. R−6: repeated full detector script until timeout; cancellation can eliminate intended sleep. P−2: returns Void for both success and timeout/error, so callers cannot distinguish readiness. V−6: parse tests do not validate actual timeout, cancellation or page readiness. No hung callback/performance outcome executed.

### `ios/FastBrowserv4/Features/Browsing/SitePacingStore.swift`

- Coverage: **full-read-assessed**; 85 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **84.0/100**. Applicable maximum: 100; C 26/30, S 17/20, M 13/15, R 13/15, P 9/10, V 6/10.
- Strengths: Bounded EMA and observed-value limits, isolated MainActor mutations, pure learning helpers with deterministic assertions in CockpitRegressionTests 55–71.
- Deductions and revision basis: C−4/S−3: persisted values bypass clamp on load/read (25–30); nonfinite input not explicitly rejected by learnedEstimate (67–75), so boundedness assumes valid numeric input. M−2: singleton defaults and lowercase-only domain normalization (78–79). R−2: whole dictionary persisted per observation with no size cap (39–44,82–84). P−1: invalid stored state has no repair signal. V−4: helper tests do not exercise corrupt persistence, NaN or domain aliases. No performance benchmark or invalid-number execution claimed.

### `ios/FastBrowserv4/Features/Browsing/SpeedDialEditView.swift`

- Coverage: **full-read-assessed**; 77 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **77.0/100**. Applicable maximum: 100; C 26/30, S 17/20, M 13/15, R 12/15, P 8/10, V 1/10.
- Strengths: Native list, URL keyboard, reorder/delete controls and explicit reset confirmation; Done accurately implies immediate edits, not Cancel (14–35,64–74). Complete read 1–77.
- Deductions and revision basis: C−4: no inline target validation or incomplete-entry cleanup; blank shortcuts remain actionable downstream. S−3: destructive per-item deletion has no undo; reset is correctly confirmed. M−2: singleton-bound state prevents easy isolated preview/fixture. R−3: each edit causes whole-list persistence, no debounce/draft (14–24; store 27). P−2: immediate saving not explained in visible copy; no malformed URL/error state. V−9: no real editor/reorder/persistence-failure assertions inspected.

### `ios/FastBrowserv4/Features/Browsing/SpeedDialEntry.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 39 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Codable value model, trims input and preserves explicit HTTP(S), strips only leading www for display (16–31). Complete read 1–39.
- Recorded deductions/risks (unfinalized): C−5/S−3: URL construction is not HTTP host validation; accepts parseable malformed/hostless targets and prepends https to unsupported scheme strings (20–23). Mutable duplicate IDs may break list identity after corrupt defaults decode. M−1: normalized destination is recomputed, raw string contract implicit. P−2: title whitespace uses a different trim set than URL; empty title/URL yields blank monogram. V−9: no searched URL/host/Unicode/identity assertions. HTTP acceptance is not proof of ATS bypass.

### `ios/FastBrowserv4/Features/Browsing/SpeedDialHomeView.swift`

- Coverage: **full-read-assessed**; 179 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **79.0/100**. Applicable maximum: 100; C 27/30, S 18/20, M 13/15, R 13/15, P 7/10, V 1/10.
- Strengths: Lazy two-column grid, local monogram rather than unsolicited remote favicon fetch, injected open action and semantic headings; keeps Edit reachable on empty list. Complete read 1–179.
- Deductions and revision basis: C−3: every entry remains enabled even if resolved URL absent; duplicate persisted IDs affect list identity (24–29). S−2: destination host not visible when a title exists, making user-created misleading labels harder to spot. M−2: shared store and hardcoded styling in view. R−2: glass/shadows per tile need device measurement, spring ignores Reduce Motion (149–177). P−3: fixed two columns/64-point badges, one-line captions and accessible monogram duplication unverified at large text. V−9: no rendered interaction/accessibility/invalid-target assertions inspected.

### `ios/FastBrowserv4/Features/Browsing/SpeedDialStore.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 101 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Versioned defaults key, deterministic ordering and narrow known-title/URL migrations; native reorder helpers and reset available. Complete read 1–101.
- Recorded deductions/risks (unfinalized): C−6: decode failure silently replaces saved list with defaults; migrating title+URL cannot distinguish a user-created matching shortcut from a built-in one despite promise (42–55). S−5: full target URLs retained in ordinary defaults and invalid/duplicate entries accepted without recovery. M−3: global defaults and migration policy hardwired. R−5: every character binding change serializes the entire list through didSet (26–27,97–99). P−2: persistence failure silent; blank added shortcut persists immediately. V−9: no migration/corrupt-store/reorder assertions found. No remote checks of built-in destinations performed.

### `ios/FastBrowserv4/Features/Browsing/TabManagerView.swift`

- Coverage: **full-read-assessed**; 120 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **78.0/100**. Applicable maximum: 100; C 27/30, S 17/20, M 14/15, R 13/15, P 6/10, V 1/10.
- Strengths: Stable tab IDs in lazy grid, close button is correctly a sibling rather than nested Button, snapshots clipped and non-hit-testing; existing tab controls reused. Complete read 1–120.
- Deductions and revision basis: C−3: action closures bind mutable indices rather than stable tab identities (11,39,58), requiring current view/state alignment. S−3: displays captured page content with no independent redaction; root lock owns access, so no confirmed leak. M−1: card selection styling repeats index policy. R−2: full snapshot images can retain sizeable memory; no local thumbnail sizing. P−4: close button lacks explicit accessibility label/minimum 44-point hit target (41–51), selected state communicated visually only (105–115). V−9: no UI close-vs-select, large-text or snapshot lifecycle assertions inspected.

### `ios/FastBrowserv4/Features/Browsing/WebViewConfigurationFactory.swift`

- Coverage: **full-read-assessed**; 165 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **72.0/100**. Applicable maximum: 100; C 25/30, S 14/20, M 12/15, R 11/15, P 8/10, V 2/10.
- Strengths: Explicit store identity, shared configuration construction, debug-independent content rules and logged compilation failures; process-pool cache has a release path (24–40,56–69,140–162).
- Deductions and revision basis: C−5/S−6: prepare sets isReady even if rule compilation fails (18–20,159–162), with no degraded-protection status; rules like .*track(ing|er).* can match functional resources (150), a compatibility risk not demonstrated breakage. M−3: unrelated injection policies always bundled. R−4: one retained pool per UUID until burn and repeated compile on each prepare; installed detector/banner/recorder scripts affect every page. P−2: viewport derives from UIScreen.main rather than actual scene sizing (43–44); autoplay enabled for all media (71). V−8: no inspected compilation, content-rule, isolation or script-behavior assertions. No claim that separate WKProcessPool objects guarantee separate OS processes.

### `ios/FastBrowserv4/Features/Browsing/WebViewWrapper.swift`

- Coverage: **full-read-assessed**; 186 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **72.0/100**. Applicable maximum: 100; C 24/30, S 14/20, M 12/15, R 12/15, P 8/10, V 2/10.
- Strengths: Native WKWebView wrapper, explicit KVO invalidation/message-handler removal, weak view-model reference, cancellation-sensitive load-failure handling, and target-host gate on rcrObserver (38–41,123–139,174–177).
- Deductions and revision basis: C−6: delayed delegate Tasks are not tied to a navigation/view generation (71–119), and didFinish can begin run/autofill work immediately after queued restore triggers a reload (108–119). S−6: loginResponse lacks comparable origin/frame/attempt gate (179–180); actual harmful consumer effects still require full caller assessment. No single-window web-content-process termination recovery method exists in full file. M−3: independent Tasks repeat state updates. R−3: tab strongly owns view and coordinator strongly owns tab; dismantle breaks it, but other abandonment paths require lifecycle verification. P−2: no denied/external navigation policy besides unconditional allow (154). V−8: no source-search match for meaningful wrapper lifecycle tests. F12 origin defect is owned in transfer service.

### `ios/FastBrowserv4/Features/Cards/BrowserViewModel+Cards.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 123 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Explicit single/grid/replay routing and empty-wallet feedback, native async fill calls with shared summary and bounded per-call timeout (14–23,104–121). Complete read 1–123.
- Recorded deductions/risks (unfinalized): C−7/S−7: unretained repeated-press Tasks have no serialization, scene/document/store generation or cancellation ownership (32–41,50–67); stale fill/toast risk across navigation or lock, not executed. canFillCards checks enabled grid sessions rather than live webViews (22). M−2: task/error aggregation repeated in two entry points. R−3: overlapping presses can run several page fills; no local busy state. P−2: summary drops failure reason and partial-success distinction; Armed wording is general but searched autoFillCardIfArmed has only grid caller. V−8: no direct routing, replay-switch or overlapping-fill assertions inspected. F18 covers origin/consent and truthful status.

### `ios/FastBrowserv4/Features/Cards/CardAssignment.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 112 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Pure Sendable modulo planning, no empty-wallet indexing, negative-offset normalization and skipped-window positions; direct tests cover repeat/same/empty/stale-offset cases (CardAutofillTests 21–124). Complete read 1–112.
- Recorded deductions/risks (unfinalized): C−2/S−2: offset+position and offset+1 can overflow at Int extremes (70,102), though normal vault clamping makes that a public-helper robustness gap, not an observed UI failure. M−1: plan silently overwrites duplicate window indices (86–93), relying on unique caller identities. P−1: leader means position zero, not necessarily controller-designated leader; caller order must match wording. V−2: no duplicate-window, negative-position or extreme-integer assertion. No penalty for absent persistence or WebKit work owned elsewhere.

### `ios/FastBrowserv4/Features/Cards/CardFieldKind.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 202 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Exact autocomplete tokens, guarded month/year heuristics, clear preservation of empty input, and card-specific replacement before replay; CardAutofillTests 174–265 covers normal and several false-positive hints.
- Recorded deductions/risks (unfinalized): C−11/S−11: generic verificationcode becomes securityCode (69), and one-time-code token is not a veto; substitute then writes card CVV (158–159,180–184). Token-first classification bypasses password exclusion (26–28); cc-given-name/cc-family-name both get full cardholder name (54,160–161). M−4: native and JS classifiers differ despite parity intent. R−1: repeated normalization allocations. P−2: stated 'only clearly card fields' guarantee is too strong. V−4: inspected cases omit OTP and conflicting autocomplete/type. See F4.

### `ios/FastBrowserv4/Features/Cards/CardFillService.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 52 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Shares one card-fill path, passes values as arguments instead of interpolating script source, sanitizes JS errors, and bounds native waiting with ContinuousClock (18–42).
- Recorded deductions/risks (unfinalized): C−6/S−6: cancellation checked only after dispatch, and cancellation/timeout do not cancel the in-page script (18–42), so a failed-looking call can still fill; cancelled branch does not settle latch. R−5: 12ms polling on MainActor per fill rather than event-driven completion. M−2: timeout/result lifecycle spread across callback and polling. P−1: timeout semantics are not guaranteed no-write semantics. V−9: no late-callback/cancel interaction assertion inspected. Page-world execution alone is not a vulnerability finding.

### `ios/FastBrowserv4/Features/Cards/CardFormView.swift`

- Coverage: **full-read-assessed**; 277 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **77.0/100**. Applicable maximum: 100; C 24/30, S 15/20, M 12/15, R 14/15, P 8/10, V 4/10.
- Strengths: Secure CVV entry with explicit reveal, native content type/focus/Form, empty-input save gate and visible secure-read error; formatExpiry has direct tests (218–230). Complete read 1–240,241–277.
- Deductions and revision basis: C−6: formatExpiry truncates pasted MM/YYYY to first four digits, so 12/2029 becomes 12/20 despite parser allowing four-digit years (32–40,219); >=3 expiry digits accepts a one-digit year. S−5: dismisses on vault success even when metadata save failed; retains full PAN/CVV in state with no explicit scene/disappearance reset (242–244,271–274). M−3: parsing/validation/save choreography lives in view. R−1: synchronous secure reads/save. P−2: error attributes every false outcome to Keychain; fixed-size preview can shrink. Soft checksum/CVV-length warnings are deliberate, not automatically bugs. V−6: formatting tests omit four-digit pasted year, editing failures and lifecycle privacy.

### `ios/FastBrowserv4/Features/Cards/CardKeychainService.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 77 logical lines.
- Previous score: 89/100 (provisional).
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Separate service namespace, device-only unlocked accessibility, update/add status guard and idempotent typed deletion (26–41,59–75).
- Recorded deductions/risks (unfinalized): C−3/S−3: read failure and decode corruption collapse to nil (53–56); save normalizes digits but does not distinguish invalid records from storage failure (17–24). M−2: no injectable Security adapter. R−1: synchronous secure operations require callers to manage thread cost. P−1: Bool write API loses diagnostic status. V−8: no inspected fault-injected storage round-trip tests. No automatic legal/compliance deduction for storing CVV. Revised down for failure visibility and verification, not storage technology.

### `ios/FastBrowserv4/Features/Cards/CardVault.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 275 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: One snapshot/assignment source, gates initial metadata insertion on successful Keychain write, clamps rotation after reload, and logs fetch/save failures. Complete read 1–220,221–275.
- Recorded deductions/risks (unfinalized): C−11/S−10: add/update/duplicate return true after save() swallows failure (168–179,193–206,231–238,267–273); secure/model state can diverge. delete ignores typed secure outcome and removes metadata anyway (209–215). Fetch failure empties wallet and resets saved offset (70–76,105–110). M−4: singleton coordinates defaults, model context, secure store and ordering without transaction result. R−4: synchronous Keychain and repeated full fetch/resequence/save on main actor. P−2: last4 publicly logged on secret read failure (128), no actionable caller outcome. V−8: pure assignment tests do not cover actual vault persistence/failure/reorder. F6 extension; failures not induced.

### `ios/FastBrowserv4/Features/Cards/CardsView.swift`

- Coverage: **full-read-assessed**; 478 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **65.0/100**. Applicable maximum: 100; C 23/30, S 12/20, M 11/15, R 11/15, P 7/10, V 1/10.
- Strengths: Accurate disabled-center map retains physical holes, accessible tile labels, native reorder/menus and masked-by-default display; explicit deletion confirmation exists for swipe/context menu (192–215,268–323). Complete read 1–220,221–450,451–478.
- Deductions and revision basis: C−7/S−8: edit-mode onDelete bypasses confirmation (80–81,473–476); deletion promise assumes ignored Keychain result (150; CardVault 209–215). Revealed PAN stays in State until another reveal toggle, with no scene/disappearance/deletion reset (453–464). M−4: 478-line view combines map, secrets, mutations and feedback. R−4: row windowsUsing rebuilds map and scans cards per row (432–440); sync secure read. P−3: 'never sent anywhere' (95) conflicts with intended injection into third-party checkout pages; duplicate error conflates read/write failures; fixed 9-point map text. V−9: no actual map/reorder/delete/lock/reveal UI assertions. F6/F18; no external transfer executed.

### `ios/FastBrowserv4/Features/Cards/JavaScriptInjectionService+CardFill.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 436 logical lines.
- Previous score: 88/100 (provisional).
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: No intentional submit/click operation; skips disabled/readonly controls; bounded same-origin frame traversal; native property setters and a second scan handle framework re-renders.
- Recorded deductions/risks (unfinalized): C−13/S−10: first pass segments PAN (318–336) but retry writes the full PAN into every short number field (390–408); generic verificationcode matches CVV (163). Field writes return filled without reading back after page handlers (233–243), and retry may double-count filled relative to found (423). M−5: classifier duplicates/diverges from native one. R−4: scans every input/select across up to 40 documents twice. P−2: outcome counts imply success more strongly than verified DOM state supports. V−8: reviewed card-test excerpts do not execute this JS or cover the segmented retry. Revised down for F4/F5.

### `ios/FastBrowserv4/Features/Cards/QuadController+Cards.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 178 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Shared enabled-session assignment excludes disabled cells, parallel windows avoid serial timeout accumulation, and direct summary assertions cover normal/empty results (18–28,41–75). Complete read 1–178.
- Recorded deductions/risks (unfinalized): C−11/S−11: 600ms delayed autofill re-resolves only index, not store/document or original navigation, and does not recheck disabled state (108–124). Persistently armed fills have no site allowlist/confirmation here; heuristic fields select targets (F4). fillCard updates session after await without identity check (89–99); spawned Tasks lack propagated cancellation. M−4: assignment/reporting/auto-trigger/substitution mixed. R−4: per-window unstructured tasks and repeated secure reads. P−3: toast says Filled based on found, not verified writes, even after setters fail (167–176); windows increments even for no-webview (69). V−6: summary/math tests do not exercise async binding, timeout or actual DOM writes. F18; no actual card disclosure demonstrated.

### `ios/FastBrowserv4/Features/Cards/SavedCard.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 255 logical lines.
- Previous score: 89/100 (provisional).
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Separates PAN/CVV into a Codable secret payload, keeps value snapshots independent of SwiftData, preserves overlong formatting input, and provides real pure helpers exercised by CardAutofillTests 128–170,423–444. Complete read 1–255.
- Recorded deductions/risks (unfinalized): C−5/S−4: mutable last4/month/year are unchecked; masked appends last4 verbatim (165–178), so the helper's only-four-readable promise depends on callers. digits uses Unicode isNumber (137–138), unlike JS ASCII digit extraction, and expiry uses the user's current calendar (222–227), although payment dates use Gregorian years; non-Gregorian behavior unexecuted. M−2: model, network policy, display formatting and JS payload share one file. P−2: metadata including holder name is sensitive even without PAN. V−4: normal brand/math tests omit malformed metadata, Unicode/calendar and persistence round trips. Revised below 89 for actual invariant/interop gaps; no automatic CVV compliance verdict.

### `ios/FastBrowserv4/Features/Runs/AttemptRecord.swift`

- Coverage: **full-read-assessed**; 93 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **80.0/100**. Applicable maximum: 100; C 25/30, S 14/20, M 13/15, R 15/15, P 9/10, V 4/10.
- Strengths: Indexed query fields, no literal password property, typed status facade and explicit judge metadata; in-memory record tests appear in RunSafetyTests.
- Deductions and revision basis: C−5: uniqueness only on random id, not documented credential/password/target tuple (11–25), so fetch-failure insert can duplicate records; invalid persisted status silently becomes pending (50–52). S−6: passwordHash remains an unsalted offline verifier (17–19; ScreenshotStorage 140–144), full result URL/title may carry sensitive data. M−2: judge verdict/source/confidence and index/count invariants are free-form (20–48). P−1: no invalid/corrupt status presentation. V−6: no inspected migration/uniqueness or malformed-record coverage. F15; plaintext passwords are not stored in the model.

### `ios/FastBrowserv4/Features/Runs/AttemptTrackingService.swift`

- Coverage: **full-read-assessed**; 207 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **63.0/100**. Applicable maximum: 100; C 19/30, S 11/20, M 11/15, R 10/15, P 8/10, V 4/10.
- Strengths: Shared predicates scope results to credential and target domain, in-place record updates, bulk count fetch, and scoped clear operations; RunSafetyTests exercises selected in-memory finish cases.
- Deductions and revision basis: C−11/S−9: recordAttempt updates any existing terminal row although comment says pending-only (65–108); read errors can become fresh inserts, writes ignored while returning a record (92–128). credentialIsFinished counts historic unique hashes against current count rather than current password membership (60–62), so replaced passwords can be skipped. clearAll deletes every screenshot, including parked thumbnails sharing the directory (196–205; ParkedSessionStore 101–104). M−4: persistence failures erased from API. R−5: fetch-all for existence/count and repeated main-actor saves, no limits (22–30,43–62,153–160). P−2: 'bulletproof' promise unsupported. V−6: no inspected save-failure, edited-password or cross-owner screenshot-deletion assertion. F14/F16.

### `ios/FastBrowserv4/Features/Runs/NeedsReviewStore.swift`

- Coverage: **full-read-assessed**; 92 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **68.0/100**. Applicable maximum: 100; C 20/30, S 10/20, M 12/15, R 12/15, P 8/10, V 6/10.
- Strengths: Quarantine rather than immediate removal, duplicate-ID guard, separate per-run flags and explicit keep/remove APIs (24–58).
- Deductions and revision basis: C−10/S−10: confirmDelete ignores typed Keychain deletion outcome and model save failure, then removes review entries anyway (63–70), bypassing VaultViewModel's error contract. keep clears permanent block but not terminal AttemptRecord rows that credentialIsFinished can still use to skip (53–57; AttemptTrackingService 43–62), a cross-store inconsistency risk. M−3: singleton coordinates three stores without transaction result. R−3: full-array linear membership/removal and serialization per mutation. P−2: decode/save failures are silent (82–90). V−4: RunSafetyTests 158–235 meaningfully exercises flag/idempotence/keep/happy deletion, but omits secure-storage failure and keep-and-rerun with terminal attempts. F6 extension; caller confirmation does not make failed storage mutation safe.

### `ios/FastBrowserv4/Features/Runs/NeedsReviewView.swift`

- Coverage: **full-read-assessed**; 155 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **71.0/100**. Applicable maximum: 100; C 24/30, S 14/20, M 13/15, R 11/15, P 8/10, V 1/10.
- Strengths: Explicit individual/bulk delete confirmation, disabled full-swipe deletion, preserves missing-credential cleanup and native List/empty state (77–97,125–153).
- Deductions and revision basis: C−6/S−6: confirmDelete returns no failure result, so view dismisses pending deletion regardless of secure/model outcome (136–153; store 63–70). Keep promise (49) does not account for retained terminal attempt records. M−2: persistence lookup/actions embedded in presentation. R−4: each row lookup scans all credentials and bulk operations synchronously repeat whole-store saves (30–31,65–66,146–153). P−2: embedded mode still wraps its own NavigationStack (35), potential nested navigation; no deletion progress/error state. V−9: RunSafetyTests covers store logic, not these dialogs or error presentation. F6/F16; rendered navigation behavior untested.

### `ios/FastBrowserv4/Features/Runs/PermaDisabledStore.swift`

- Coverage: **full-read-assessed**; 38 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **82.0/100**. Applicable maximum: 100; C 28/30, S 17/20, M 13/15, R 11/15, P 9/10, V 4/10.
- Strengths: Set semantics prevent duplicate flags, idempotent removal and explicit clear API (14–37); no credentials or passwords persisted here.
- Deductions and revision basis: C−2/S−3: malformed stored array falls back to no blocks without error (15), and policy blocks a credential on all sites by design, so false positives require reliable review clearing. M−2: separate defaults state must remain consistent with NeedsReviewStore. R−4: set reconstructed from whole saved array on each isDisabled call (14–26). P−1: no origin/reason in this store to explain a block; supplied by adjacent review flow. V−6: RunSafetyTests 187–203 exercises mark/clear via Keep but not persisted corruption or reload. No demand for networking or encryption of nonsecret IDs.

### `ios/FastBrowserv4/Features/Runs/QueuePillView.swift`

- Coverage: **full-read-assessed**; 332 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **73.0/100**. Applicable maximum: 100; C 25/30, S 17/20, M 12/15, R 13/15, P 5/10, V 1/10.
- Strengths: Upcoming list bounded to eight, completed list lazy and height-capped, native buttons with labels/selected speed traits, optional freeze/result actions (44–105,155–175).
- Deductions and revision basis: C−5: most callbacks default to no-op yet enabled controls still render (23–28,185–205); header completedCount and completed list count can diverge (66,137), model validity depends on callers. S−3: all completed items use green check even when exhausted/disabled, potentially implying successful login (303–318); no real outcome stored in RCRQueueItem. M−3: loose color/status strings duplicate typed RunStatusStyle and unused showAll state (9–12,33). R−2: repeated pulse animations lack Reduce Motion branch (126–131,277–282). P−5: 30×26 speed controls and 28-point command rows, dense fixed 9-point text/HStack may overflow narrow windows (162,230–235). V−9: no inspected control-wiring/layout/VoiceOver assertions. Runtime overflow not claimed.

### `ios/FastBrowserv4/Features/Runs/ResultDetailView.swift`

- Coverage: **full-read-assessed**; 89 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **74.0/100**. Applicable maximum: 100; C 24/30, S 16/20, M 13/15, R 13/15, P 7/10, V 1/10.
- Strengths: Async screenshot loading, selectable metadata, semantic body text and native scrolling/navigation; uses password index rather than showing password/hash (33–68).
- Deductions and revision basis: C−6: missing filename path does not clear existing screenshot, and cancelled older load can overwrite newer image (66–68); unbounded positive judgeConfidence converts to Int (41–42), risking a trap for invalid/infinite persisted values. S−4: full URL/screenshot may contain secrets and no per-view scene clear is applied; root lock is separate, so no proven exposure. M−2: raw verdict presentation coupling to ResultsView badge. R−2: full-resolution image kept in state, no local memory budget. P−3: loading/decode failure/missing image all say no screenshot captured; screenshot lacks descriptive label and headings fixed 10 points (25,80). V−9: no inspected image-race, corrupt-record or accessibility assertions.

### `ios/FastBrowserv4/Features/Runs/ResultsExportDocument.swift`

- Coverage: **full-read-assessed**; 24 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **81.0/100**. Applicable maximum: 100; C 26/30, S 18/20, M 14/15, R 13/15, P 9/10, V 1/10.
- Strengths: Native FileDocument, explicit CSV/JSON UTTypes and byte-preserving FileWrapper output; no passwords generated/serialized by this wrapper (7–22).
- Deductions and revision basis: C−4: reading a directory/non-regular wrapper produces empty Data instead of a meaningful read error (17–18). S−2: trusts upstream payload/content type; CSV safety and metadata privacy belong primarily to ResultsView. M−1: unrestricted Data has no validated format marker. R−2: whole-file buffering lacks local size bound. P−1: no malformed input distinction. V−9: no inspected round-trip or invalid-wrapper assertions. No networking or authentication obligations imposed on this adapter.

### `ios/FastBrowserv4/Features/Runs/ResultsView.swift`

- Coverage: **full-read-assessed**; 619 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **59.0/100**. Applicable maximum: 100; C 21/30, S 12/20, M 10/15, R 9/15, P 6/10, V 1/10.
- Strengths: Filters export through same selection as display, native file exporter and delete confirmation, lazy screenshot grid and off-main thumbnail loading; export omits plaintext passwords and fingerprints (134–210,267–291).
- Deductions and revision basis: C−9: csvEscape fails to quote standalone carriage return and does not protect spreadsheet formula prefixes (172–175); TempDisabledList refresh checks count only, missing changed expiries/membership at same count (521–525). Thumbnail tasks retain stale images on nil/late result (403–405). S−8: Clear All delegates to deletion of shared screenshot directory including parked thumbnails (112; F14); exported username/reason/URL can become a spreadsheet formula (F17), depending on external spreadsheet. Clear All resets blocks but leaves NeedsReview entries, so visible state can disagree. M−5: 619-line file couples export, timers, list/grid, status policy. R−6: full-history query/repeated filtering, synchronous CSV/JSON export and O(entries×credentials) resolution every tick (37–48,134–210,536–545). P−4: errors from exporter/encoding ignored (129,210); filter-empty says no attempts; tiny badges and unlabeled clear-cooldown button. V−9: no matched export/filter/same-count refresh or delete-failure UI assertions. No spreadsheet or UI execution performed.

### `ios/FastBrowserv4/Features/Runs/RunStatusStyle.swift`

- Coverage: **full-read-assessed**; 141 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **86.0/100**. Applicable maximum: 100; C 27/30, S 19/20, M 14/15, R 15/15, P 9/10, V 2/10.
- Strengths: Exhaustive enum switches for color/label/icon, typed adapters from single/grid statuses and text/icon alternatives to color-only state (24–124).
- Deductions and revision basis: C−3: displayStatus returns paused/frozen even for idle/finished/nonrunning sessions (136–139); appropriate caller scoping is required, and stale frozen state is present in F16. S−1: presentation cannot prove a paused attempt has ceased side effects. M−1: status precedence hardcoded separately from running state. P−1: finished always green and needsAttention excludes other failure-like states by design; caller must supply accurate distinction. V−8: no direct matched mapping/precedence assertions found in unit-source search. No performance or unrelated persistence penalty.

### `ios/FastBrowserv4/Features/Runs/ScreenshotOCRService.swift`

- Coverage: **full-read-assessed**; 125 logical lines.
- Previous score: 88/100 (provisional).
- Revised static score: **69.0/100**; change -19.0. Applicable maximum: 100; C 23/30, S 16/20, M 12/15, R 9/15, P 7/10, V 2/10.
- Strengths: Uses on-device Vision without networking, handles missing CGImage/errors as unknown, and gives locked/captcha/failure precedence over success (21–59,65–123).
- Deductions and revision basis: C−7/S−4: broad success words such as deposit/dashboard/cashier need no authenticated context (108–119), while generic invalid/please verify can misclassify unrelated content (78–103). It is a heuristic used by a later judge, not proof of authentication or automatic deletion. M−3: private category matcher is hard to test independently and error/empty text collapse. R−6: synchronous handler.perform inside nonisolated async function has no explicit detached execution, timeout or request cancellation (33–59); with approachable-concurrency settings, actual executor must be verified, so off-main guarantee is unproven rather than asserted broken. P−3: auto-detected language but English-only classifier. V−8: AI tests pass synthetic category enums, not image OCR, orientation, completion failure or actual extracted text. Revised down from 88 for classifier/cancellation/verification scope.

### `ios/FastBrowserv4/Features/Runs/ScreenshotStorage.swift`

- Coverage: **full-read-assessed**; 145 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **68.0/100**. Applicable maximum: 100; C 24/30, S 13/20, M 11/15, R 11/15, P 8/10, V 1/10.
- Strengths: Atomic complete-file-protection writes, random filenames, off-main JPEG/thumbnail work and bounded-count NSCache objects (37–51,62–71,83–117).
- Deductions and revision basis: C−6: thumbnail cache key omits maxDimension (98–105); async load can repopulate cache after deletion (83–91,120–124). S−7: unsalted 64-bit truncated SHA-256 is an offline password verifier if database fingerprints are obtained (140–144), not plaintext but still sensitive; caches are not explicitly cleared on app lock. M−4: unrelated fingerprint policy shares image store; filenames not constrained here (55–57), though current writers use UUIDs. R−4: count-only caches lack byte budget; detached work has no cancellation propagation; full images can be large. P−2: delete failures silently ignored (124,131–134). V−9: no matched storage/fingerprint assertions in searched unit sources. F14/F15; no filesystem access or password recovery attempted.

### `ios/FastBrowserv4/Features/Runs/SpeedProfile.swift`

- Coverage: **full-read-assessed**; 184 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **91.0/100**. Applicable maximum: 100; C 28/30, S 18/20, M 14/15, R 15/15, P 9/10, V 7/10.
- Strengths: Typed closed profiles and pure pacing arithmetic; watchdog scales with max(1, multiplier), preserving base for ordinary nonnegative inputs; broad ordered-duration assertions in reviewed cockpit/follow-leader tests.
- Deductions and revision basis: C−2/S−2: public scaling helpers accept negative/nonfinite bases with no contract enforcement (156–162); current inspected waits use positive constants, so this is robustness not a proven production crash. M−1: policy constants span numerous separate switches. P−1: comments promise no wedge although callers/cancellation determine that, not timing enum alone. V−3: no invalid saved value, duration extremes or live profile-switch assertions; defaults test mutates global state. No arbitrary networking/storage deductions.

### `ios/FastBrowserv4/Features/Runs/TempDisabledStore.swift`

- Coverage: **full-read-assessed**; 65 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **78.0/100**. Applicable maximum: 100; C 26/30, S 17/20, M 13/15, R 11/15, P 9/10, V 2/10.
- Strengths: Persisted one-hour expiry, lazy expiry cleanup, one captured now in bulk filter, explicit clear/purge operations (23–64).
- Deductions and revision basis: C−4/S−3: cooldown depends on wall-clock changes and accepts any persisted timestamp (18,25,31); a clock rollback can lengthen cooldown, corruption may suppress intended protection. M−2: clock and defaults not injected. R−4: entire dictionary read for every queue membership and rewrite per expired entry (29–34,51–54). P−1: expired entries remain until touched/purged. V−8: no matching expiry/clock/round-trip assertions found in searched test sources. Cross-site credential-wide policy is documented, not automatically a defect.

### `ios/FastBrowserv4/Features/Settings/AppSettingsView.swift`

- Coverage: **full-read-assessed**; 222 logical lines.
- Previous score: 84/100 (provisional).
- Revised static score: **76.0/100**; change -8.0. Applicable maximum: 100; C 23/30, S 17/20, M 12/15, R 14/15, P 8/10, V 2/10.
- Strengths: Native bounded controls (65–75), shared autofill keys (8–9), explicit opt-in preconnection disclosure (177–181), and build/version read from the bundle (185–186).
- Deductions and revision basis: C−7: site-address validation calls a resolver that turns arbitrary text into a search URL (22–32; BrowserViewModel 559–580), so it does not enforce the advertised web-address input. S−3: sensitive feature assurances (61,114) need stronger cross-feature guarantees than this UI can establish; no actual AI password transfer is asserted here. M−3: many raw defaults and two resolver-backed bindings. R−1: normalization also runs on dismissal (217–219). P−2: normalizing an invalid target into search is surprising. V−8: no settings interaction assertion inspected. Revised down for confirmed target-validation mismatch.

### `ios/FastBrowserv4/Features/Settings/SettingsKey.swift`

- Coverage: **full-read-assessed**; 13 logical lines.
- Previous score: 87/100 (provisional).
- Revised static score: **93.0/100**; change +6.0. Applicable maximum: 100; C 30/30, S 20/20, M 14/15, R 15/15, P 10/10, V 4/10.
- Strengths: Lines 7–12 centralize the three declared shared keys without changing persisted spellings; no runtime state or sensitive values.
- Deductions and revision basis: M−1: raw String keys do not encode value types/defaults. V−6: callers were inspected, but no reviewed assertion pins all three reader/writer/default contracts. No deduction for unrelated settings strings or for lack of networking. Revision upward reflects its narrow actual responsibility, not its size.

### `ios/FastBrowserv4/Features/Settings/SiteSetting.swift`

- Coverage: **full-read-assessed**; 31 logical lines.
- Previous score: 90/100 (provisional).
- Revised static score: **82.0/100**; change -8.0. Applicable maximum: 100; C 26/30, S 17/20, M 13/15, R 15/15, P 9/10, V 2/10.
- Strengths: Lines 6–8 index and uniquely identify the domain; 21–27 default to automatic selectors with submission disabled.
- Deductions and revision basis: C−4/S−3: mutable retry count/delay and selectors have no model-level invariant; domain initialization only lowercases rather than canonicalizing URL/host aliases (19–27). M−2: defaults and constraints are also represented in SiteSettingsView. P−1: isSureLoginEnabled can remain true while auto-login is false; consumer must interpret it. V−8: no persisted-model round-trip or malformed-value assertions inspected. Revised down for invariants, not for absent responsibilities.

### `ios/FastBrowserv4/Features/Settings/SiteSettingsView.swift`

- Coverage: **full-read-assessed**; 169 logical lines.
- Previous score: 78/100 (provisional).
- Revised static score: **72.0/100**; change -6.0. Applicable maximum: 100; C 23/30, S 14/20, M 12/15, R 14/15, P 8/10, V 1/10.
- Strengths: Lines 33–50 explain selector overrides; 60–65 constrain retries/delay; 163–165 invalidate the site's cached settings.
- Deductions and revision basis: C−7/S−6: load treats fetch failure like no row (114–128); Save mutates model and UserDefaults then dismisses without checking durable save (140–167). M−3: separate draft state, persistence and pacing policy are coupled. R−1: synchronous fetch on presentation. P−2: 'Cancel' does not undo the immediately applied pacing reset (90–92). V−9: no save-failure or cancel/reset assertion inspected. Revised down for non-atomic settings and undisclosed immediate action.

### `ios/FastBrowserv4/Features/Vault/BiometricService.swift`

- Coverage: **full-read-assessed**; 60 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **58.0/100**. Applicable maximum: 100; C 18/30, S 6/20, M 12/15, R 14/15, P 7/10, V 1/10.
- Strengths: Uses device-owner authentication with passcode support (25,35–38), catches evaluation failure and exposes native biometric names.
- Deductions and revision basis: C−12/S−14: every canEvaluatePolicy failure unlocks without inspecting its error (24–31), not only the no-passcode case described in the comment; authenticate completion can overwrite a later lock because lock neither invalidates the context nor advances an epoch (34–48). M−3: LAContext creation is hardwired, preventing deterministic failure injection. R−1: outstanding requests not invalidated. P−3: 'Use Passcode' is a cancel title, not an implemented alternate action (22). V−9: no authentication lifecycle regression assertion inspected. See F1; no device bypass was executed.

### `ios/FastBrowserv4/Features/Vault/Credential.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 40 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Composite uniqueness and lookup indexes (6–7); passwords themselves are not model fields; explicit usage timestamps and stable ID.
- Recorded deductions/risks (unfinalized): C−3: initializer lowercases but does not apply shared domain canonicalization (26). S−3: optional totpSecret sits in ordinary SwiftData metadata (13,29); actual population and protection need verification, so this is a latent storage risk, not a proven exposed secret. M−1/P−1: no schema-level domain contract beyond a String. V−6: VaultSortTests covers display normalization but not uniqueness/migration or secret-field persistence.

### `ios/FastBrowserv4/Features/Vault/CredentialDetailView.swift`

- Coverage: **full-read-assessed**; 281 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **65.0/100**. Applicable maximum: 100; C 21/30, S 11/20, M 11/15, R 13/15, P 8/10, V 1/10.
- Strengths: Masks password display until explicitly revealed, confirms destructive actions, and checks Keychain write success before updating edited metadata (240–246).
- Deductions and revision basis: C−9/S−9: successful Keychain update followed by model save failure rolls back metadata only (240–260); delete error text promises data was left intact although VaultViewModel can already have deleted its password (263–276). Copy uses general pasteboard without expiration/local-only restriction (213–215), a hardening gap. M−4: editing and cross-store transactions embedded in view. R−2: Keychain read on UI task (150–152). P−2: empty username/invalid edits are not gated. V−9: no view/error-path assertions inspected. See F6.

### `ios/FastBrowserv4/Features/Vault/CredentialFormView.swift`

- Coverage: **full-read-assessed**; 126 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **60.0/100**. Applicable maximum: 100; C 18/30, S 9/20, M 11/15, R 13/15, P 8/10, V 1/10.
- Strengths: Native secure entry, ordered multiple passwords, generator-index bounds check (96–103), and explicit Cancel.
- Deductions and revision basis: C−12/S−11: ignores Keychain and model save results and always dismisses (113–124); a visible credential may lack its password. Validation accepts whitespace-only account/domain (107–110); duplicate identity reconciliation is absent in this path. M−4: persistence lives in view with no transaction abstraction. R−2: synchronous secure write on save. P−2: no failure state. V−9: no save-failure/UI regression assertion inspected. See F6.

### `ios/FastBrowserv4/Features/Vault/CredentialImportService.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 386 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Pure Sendable parsing can run off-main; shares domain normalization (191–192) and preserves order when merging passwords (199–204).
- Recorded deductions/risks (unfinalized): C−12/S−8: CSV parser removes all quote characters, including escaped doubled quotes, trims password whitespace and splits records on newlines before parsing (88–94,147–148,367–382), altering valid passwords. Combo parsing discards empty fields before identifying login (265–270); preview does not reject an empty email domain whereas parser does (276–281 versus 339–347). M−4: preview duplicates parser logic. R−4: repeated array contains deduplication is quadratic for large duplicate groups (154,201,288,350). P−2: invalid CSV rows are silently skipped. V−6: inspected merge/domain tests do not cover CSV quote/newline fidelity. See F11.

### `ios/FastBrowserv4/Features/Vault/ExcludedDomain.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 48 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Unique indexed host; canonicalization strips scheme/path and only a leading www (28–46), shared by imports; VaultSortTests 76–125 and 171–178 assert normal cases.
- Recorded deductions/risks (unfinalized): C−3/S−3: failed URL parsing falls back to arbitrary input rather than validating a host (34–41), permitting ineffective exclusion strings. M−1/P−1: permissive normalizer is also used as validation by the form. V−4: no reviewed invalid host, port, IDN or IPv6 coverage. No claim that arbitrary subdomains should automatically be excluded.

### `ios/FastBrowserv4/Features/Vault/ExcludedDomainsView.swift`

- Coverage: **full-read-assessed**; 99 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **75.0/100**. Applicable maximum: 100; C 24/30, S 14/20, M 13/15, R 14/15, P 9/10, V 1/10.
- Strengths: Inline empty state keeps Add usable (32–52); canonicalizes and checks duplicates (84–95); native list/swipe actions.
- Deductions and revision basis: C−6/S−6: fetch failure treated as missing row and insert/remove rely on autosave without feedback (67–69,88–97). M−2: persistence in view. R−1: synchronous fetch on Add. P−1: validation is nonempty-only. V−9: no persistence-failure or interaction assertion inspected. Autosave existence is acknowledged; lack of explicit save is not itself proof nothing persists.

### `ios/FastBrowserv4/Features/Vault/ImportCredentialsView.swift`

- Coverage: **full-read-assessed**; 411 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **56.0/100**. Applicable maximum: 100; C 19/30, S 10/20, M 10/15, R 9/15, P 7/10, V 1/10.
- Strengths: Debounces preview and moves parsing off-main (66–78); balances security-scoped access after reading (290–319); merges duplicate credentials rather than always inserting.
- Deductions and revision basis: C−11/S−10: inserts model before Keychain success, ignores final save errors, and returns success-shaped counts (375–400); failed secure reads appear empty and can lead to destructive merge replacement (377–382). M−5: UI and transaction orchestration coupled. R−6: per-item fetch and Keychain work run synchronously in persistImported (367–394); detached parsing has no size bound or cancellation propagation. P−3: all result strings, including errors, get a green check (113–117,236–239); source paste is cleared for any nonempty parse regardless of persistence success (343–346). V−9: no importer transaction/UI assertions inspected. See F6/F11.

### `ios/FastBrowserv4/Features/Vault/KeychainService.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 129 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Update-then-add only on item-not-found (58–63); device-only unlocked accessibility; idempotent typed deletion distinguishes missing and failed (110–127).
- Recorded deductions/risks (unfinalized): C−5/S−4: read failures and corrupt multi-payloads collapse into [] (70–79,93–96), unsafe for callers that merge then write; a legacy single password beginning with the magic prefix is misinterpreted (20–24,39–44,72). M−3: raw versus JSON versioning and hardwired Security calls. R−2: batchGetPasswords performs one synchronous secure lookup per ID (99–107). P−1: read contract loses actionable status despite typed deletion. V−8: no fault-injected secure-storage assertions inspected. Existing OS accessibility is a strength, not a guarantee of app-lock enforcement.

### `ios/FastBrowserv4/Features/Vault/PasswordGeneratorService.swift`

- Coverage: **full-read-assessed**; 74 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **71.0/100**. Applicable maximum: 100; C 20/30, S 14/20, M 12/15, R 14/15, P 8/10, V 3/10.
- Strengths: Uses SecRandomCopyBytes with bounded retries and returns empty on entropy failure (25–30); caller exposes bounded length.
- Deductions and revision basis: C−10/S−6: byte scaling at 33–35 is biased unless alphabet size divides 256; all-options alphabet is 88, so symbols get unequal 2/256 or 3/256 mass. Negative lengths are not guarded at 25; UI bounds make that a service robustness issue. Strength score is a composition heuristic, not resistance to guessability (41–56). M−3/P−2: 'unbiased' comment is false; options do not guarantee at least one selected class. R−1: no input length cap in service. V−7: AuditFixTests 118–135 checks length/empty alphabet, not distribution or entropy failure. See F8.

### `ios/FastBrowserv4/Features/Vault/PasswordGeneratorView.swift`

- Coverage: **full-read-assessed**; 123 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **76.0/100**. Applicable maximum: 100; C 25/30, S 14/20, M 13/15, R 15/15, P 8/10, V 1/10.
- Strengths: Native length slider restricts UI calls to 8…64; use/copy controls are shown only for a generated value; success haptic accompanies copy.
- Deductions and revision basis: C−5: changing options does not regenerate/invalidate the existing password (51–57,87–92), allowing Use of a password made with previous options. S−6: unrestricted general pasteboard write (36–38); plaintext display is intentional but has no scene-change clearing. M−2: string-valued strength presentation mapping is separate from service policy. P−2: all categories can be off with no explanation when generation yields empty (54–69). V−9: no UI state/clipboard assertion inspected.

### `ios/FastBrowserv4/Features/Vault/VaultView.swift`

- Coverage: **full-read-assessed**; 498 logical lines.
- Previous score: 88/100 (provisional).
- Revised static score: **66.0/100**; change -22.0. Applicable maximum: 100; C 23/30, S 13/20, M 11/15, R 10/15, P 8/10, V 1/10.
- Strengths: Debounced search, cached groups, native list, confirmations for deletion, and detached password-count reads (62–68,120–156,484–489).
- Deductions and revision basis: C−7: password/attempt counts refresh initially and after Results, not after add/import/edit sheets (86–118); cached grouping observes arrays but not an explicit sort-field change token (76–80), an invalidation risk. S−7: swipe Exclude immediately deletes credentials through bulkMove without its bulk confirmation (400–402), and failed-delete copy overpromises retained data (174,481; F6). M−4: 498-line presentation also owns cache and mutation feedback. R−5: excludedDomainSet is rebuilt in a per-credential filter (32–39), bulk mutations are synchronous. P−2: stale count risk. V−9: inspected tests exercise pure sorting, not this cache/UI flow. Revised down for operational and cache gaps.

### `ios/FastBrowserv4/Features/Vault/VaultViewModel.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 180 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Typed deletion distinguishes not-found from failure; bulk operations return failed IDs; deterministic sort tie-breakers (139–177) are meaningfully asserted by VaultSortTests.
- Recorded deductions/risks (unfinalized): C−10/S−10: deletes Keychain secret before SwiftData save, then rolls back only model on failure (62–74); exclusion insertions share the same context and can be rolled back by a later deletion failure (105–117). M−3: singleton secure store is not injectable. R−5: bulkDelete loops save/Keychain once per item on MainActor (79–86). P−2: success/failure contract cannot mean full data preservation. V−5: VaultSortTests 195–201 tests result construction, not failed deletion or rollback. See F6.

### `ios/FastBrowserv4/Features/Windows/DualSiteSplitPattern.swift`

- Coverage: **pending**; 86 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/FollowLeaderAction.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 489 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Typed actions/outcomes, strict versus relaxed queues, tap-fraction validation, and repair splicing are exercised in FollowLeaderUnbreakableTests.
- Recorded deductions/risks (unfinalized): C−9/S−12: describedName trusts hint.text before name/id and ledgerSummary displays it (91–115,247–250); recorder copies field value into this metadata (F3). normalizedKey drops port and lowercases a potentially case-sensitive path (457–467), a drift-detection ambiguity. Numeric conversion lacks finite/range guard at 197–200 (risk for untrusted bridge doubles). M−3: parsing, summaries, queues and sync URL policy share one file. R−6: unbounded strict queue and removeFirst per dequeue (303–316). P−2: 'never contains typed values' is false through metadata. V−3: strong pure tests omit actual recorder metadata and document integration.

### `ios/FastBrowserv4/Features/Windows/FollowLeaderLayout.swift`

- Coverage: **pending**; 206 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/FollowLeaderLedger.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 183 logical lines.
- Previous score: 92/100 (provisional).
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Bounded 250-entry history, indexed lookup, duplicate-sequence rejection, and preserved dropped/repaired state (59–65,94,109,148–154) have direct assertions in FollowLeaderUnbreakableTests.
- Recorded deductions/risks (unfinalized): C−3: mark can introduce a window not in original participants and repaired can become delivered/missed (59–65), a contract-hardening gap. S−7/P−2: accepts arbitrary summary while claiming values can never reach it (10–12,44,51); confirmed upstream leak F3 invalidates that privacy promise, though source redaction belongs upstream. M−1: summary carries no safe type. R−1: eviction rebuilds bounded offsets each overflow. V−3: tests cover bookkeeping, not tainted summaries or unexpected transition sequences. Revised down because boundary privacy was previously overcredited.

### `ios/FastBrowserv4/Features/Windows/FollowLeaderLedgerView.swift`

- Coverage: **full-read-assessed**; 303 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **72.0/100**. Applicable maximum: 100; C 25/30, S 17/20, M 12/15, R 11/15, P 6/10, V 1/10.
- Strengths: Lazy row rendering, status filters, explicit empty states, and combined accessibility labels (90–98,123–142,203–225).
- Deductions and revision basis: C−5: accessibility 'done' count omits repaired windows and always says one was repaired even if several were (222–225). S−3: directly renders summaries with no independent privacy boundary (166,224); primary fix is F3 upstream. M−3: row/status mapping duplicated across visual and spoken output. R−4: sorts window keys repeatedly per cell (180–185) and forever-pulses pending rows (293–301). P−4: fixed 22-point cells in one HStack may overflow large grids; no Reduce Motion handling. V−9: no UI/accessibility assertion inspected. Overflow/animation behavior remains unexecuted.

### `ios/FastBrowserv4/Features/Windows/FollowLeaderMode.swift`

- Coverage: **pending**; 95 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/InstantFillSnapshot.swift`

- Coverage: **pending**; 301 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/LastSessionStore.swift`

- Coverage: **full-read-assessed**; 57 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **79.0/100**. Applicable maximum: 100; C 26/30, S 16/20, M 13/15, R 15/15, P 8/10, V 1/10.
- Strengths: Small explicit versioned key, Codable snapshot, safe decode failure and bounded single-record replacement; visible summary handles missing grid size (20–29,43–55).
- Deductions and revision basis: C−4: decoded grid/focus/count invariants are unchecked in store; BrowserViewModel clears snapshot before validating grid size (285–305). S−4: full URLs may contain sensitive query data and are stored in standard defaults without sanitization/retention expiry (12–16,43–51). M−2: singleton standard defaults inhibits isolated fixtures. P−2: session means layout only; tab store identities not preserved, as caller creates fresh BrowserTab IDs (300). V−9: no matching round-trip/corrupt-data assertions found by test-source search. This is not an allegation that layout-only storage is inherently incorrect.

### `ios/FastBrowserv4/Features/Windows/ParkedSession.swift`

- Coverage: **full-read-assessed**; 62 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **79.0/100**. Applicable maximum: 100; C 24/30, S 15/20, M 13/15, R 15/15, P 9/10, V 3/10.
- Strengths: Indexed parked time, unique row ID, separates cookie-store identity from display metadata; no cookie/password material directly stored in this model.
- Deductions and revision basis: C−6/S−5: invalid persisted storeID silently returns a different random UUID on every access (49–51), so forget/replay may target unrelated empty identities rather than flag corrupt metadata. Full result URL/username and thumbnail reference remain sensitive metadata (16–22); at-rest protections of model storage not demonstrated. M−2: UUID serialized as freely mutable String and no uniqueness on storeID. P−1: no invalid-session representation. V−7: AIFeaturesTests checks distinct constructor IDs, not corruption, restart or store sharing. Explicitly a corrupt-data path, not a demonstrated normal-path loss.

### `ios/FastBrowserv4/Features/Windows/ParkedSessionStore.swift`

- Coverage: **full-read-assessed**; 154 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **62.0/100**. Applicable maximum: 100; C 19/30, S 11/20, M 11/15, R 11/15, P 8/10, V 2/10.
- Strengths: Explicit model-context attachment, separate replay filtering, off-thread thumbnail encoding through ScreenshotStorage, and asynchronous per-store burn on forget (35–45,101–107,126–138).
- Deductions and revision basis: C−11/S−9: park/detach ignore model save errors yet return/update success-shaped state (90–109,115–129). Thumbnail task may finish after forgetting row, leaving an orphan or touching deleted metadata (101–107); deletion failure does not stop store burn. M−4: singleton context plus UI counters and snapshot helper. R−4: unretained tasks; repeated fetch/sort per mutation and serial clearAll. P−2: fetch failure becomes empty sessions (45), no recoverable failure presentation. V−8: AIFeaturesTests 232–267 checks constructor identities and an unknown-store lookup, not persistence/burn/error behavior; it does not reset parked-store counters. F14; complete file read, not proof of successful replay.

### `ios/FastBrowserv4/Features/Windows/QuadBrowserView.swift`

- Coverage: **full-read-assessed**; 1195 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **56.0/100**. Applicable maximum: 100; C 19/30, S 12/20, M 9/15, R 10/15, P 5/10, V 1/10.
- Strengths: Stable store/generation view identity, host-gated RCR messages, explicit observer/handler teardown, real process-termination handoff, disabled-center placeholder, native retry and labelled follower states (11–105,180–219,258–261,588–687,946–957). Card flash uses a pulse token to avoid older resets clearing newer feedback (808–816).
- Deductions and revision basis: C−11/S−8: delegate/KVO/message Tasks mutate session without confirming ownedWebView/store/navigation identity after the actor hop (107–268); old dismantle unconditionally nils the shared session webView (72). Replacement branch removes old KVO without resetting its flag, then detachObserver(from:new) uses that global flag, risking removal from an unregistered object (42–55,97–104); SwiftUI triggering that branch is untested. didFinish starts runner work before pending storage restore and then page/card autofill (154–171), so restore reload and fills can overlap. M−6: 1,195 lines combine WebKit ownership, grid geometry and eight UI/state helpers. R−5: full-size hidden live views and unretained pulse Tasks; no reduced-motion branch. P−5: whole page combined as a button (682–687), noninteractive status strip cannot be horizontally scrolled (832–844), 32-point controls and fixed tiny text; Peek resets scroll but not scrollStart (421–428,450–453), causing a stale drag origin. V−9: no matched coordinator/view assertions; pure layout tests cannot prove lifecycle safety. No crash, data leak or rendered accessibility outcome reproduced.

### `ios/FastBrowserv4/Features/Windows/QuadController+DualSite.swift`

- Coverage: **partial-unfinalized**; 740 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Selected runner/persistence callers inspected; no complete retained assessment.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/QuadController+InstantFill.swift`

- Coverage: **pending**; 225 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/QuadController.swift`

- Coverage: **partial-unfinalized**; 2511 logical lines.
- Previous score: 83/100 (provisional).
- Revised score: **WITHHELD**. Selected run/cancellation/follow-leader callers inspected; no complete retained assessment.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/QuadDataStore.swift`

- Coverage: **full-read-assessed**; 52 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **84.0/100**. Applicable maximum: 100; C 27/30, S 17/20, M 14/15, R 14/15, P 8/10, V 4/10.
- Strengths: Sixteen visibly distinct stable UUIDs, no modulo aliasing; burns all WebKit data types then releases cached process-pool ownership (13–49). Existing ID tests check uniqueness.
- Deductions and revision basis: C−3: identifier indexes without a bounds contract/guard (32–34); current grid callers normally bound indices. S−3/P−2: comments promise every byte and absolute isolation beyond what the asynchronous removal call alone establishes; active views can repopulate a store and pending transfer is not cleared here. M−1: hardcoded capacity and array must stay aligned. R−1: store/pool removal does not retire any held web views. V−6: inspected assertions prove identity uniqueness, not cookies/storage separation or burn completion under active navigation. F12/F13 relevant; no observed WebKit isolation failure.

### `ios/FastBrowserv4/Features/Windows/QuadSession.swift`

- Coverage: **full-read-assessed**; 195 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **77.0/100**. Applicable maximum: 100; C 25/30, S 15/20, M 11/15, R 14/15, P 9/10, V 3/10.
- Strengths: MainActor observable state, weak webView, explicit credential binding and attempt-generation fields; fresh store rotates identity and view generation (71–80,181–185).
- Deductions and revision basis: C−5/S−5: mutable storeID can diverge from webViewGeneration/webView if callers bypass adoptFreshStore (22–25); adoptFreshStore itself leaves pending-transfer/watchdog/secret state to every caller. These are invariant risks, not proof every caller misuses it. M−4: numerous independently mutable run/mirror booleans permit contradictory states (51–162). R−1: stores full password arrays until caller cleanup (71). P−1: status and flags duplicate lifecycle meanings. V−7: reviewed tests assert selected fields/IDs, not transitions, process termination or secret cleanup. No deduction for lack of persistence on intentionally transient state.

### `ios/FastBrowserv4/Features/Windows/QuadSummaryBarView.swift`

- Coverage: **full-read-assessed**; 142 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **76.0/100**. Applicable maximum: 100; C 25/30, S 17/20, M 13/15, R 14/15, P 6/10, V 1/10.
- Strengths: Injected data/actions, native pause/freeze controls with explicit labels, horizontal lane strip and count display; no storage or page side effects (23–111).
- Deductions and revision basis: C−5/S−3: FreezeItem stores only isFrozen, yet every unfrozen item is labelled running even if idle/finished (18–21,69); enabled controls accept default no-op handlers (32–35). M−2: status is passed as colors rather than semantic states. R−1: eager lane HStack is reasonable for small grids but not a general bounded contract. P−4: 30×26 command targets, 9/10-point lane text, two color-only site dots and Expand text with parent gesture rather than an explicit accessible action (56,82,87,116–128; BrowserView+RunOverlays117–121). V−9: no direct control/state/accessibility assertions found. Compact layout and gesture behavior remain unexecuted.

### `ios/FastBrowserv4/Features/Windows/ReplayDeckRail.swift`

- Coverage: **full-read-assessed**; 108 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **77.0/100**. Applicable maximum: 100; C 26/30, S 15/20, M 14/15, R 14/15, P 7/10, V 1/10.
- Strengths: Stable model IDs, lazy scrolling, 44-point session targets, labelled selected traits and controller-mediated switching (18–26,59–96). No direct secure-store mutation in the view.
- Deductions and revision basis: C−4/S−5: destructive Forget immediately invokes cookie/row wipe without confirmation, progress or failure presentation (88–89; BrowserViewModel2482–2495). Saved-login wording is not proof cookies remain valid. M−1: hardcoded two-site tint extension. R−1: selection spring has no motion-preference branch. P−3: Close height only34, fixed narrow rail/13-point text, no empty-deck content within component (15–30,52,67). V−9: no matched deck selection/forget/recovery/accessibility assertions. Model-level forgetting errors are separately owned by ParkedSessionStore, F6/F14; no wipe executed.

### `ios/FastBrowserv4/Features/Windows/ReplaySite.swift`

- Coverage: **pending**; 30 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/RestoreSessionCard.swift`

- Coverage: **full-read-assessed**; 43 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **85.0/100**. Applicable maximum: 100; C 28/30, S 19/20, M 14/15, R 15/15, P 8/10, V 1/10.
- Strengths: Native labelled buttons, semantic text styles, injected actions and no persistence side effects in view (7–35).
- Deductions and revision basis: C−2: offers Restore regardless of whether snapshot has valid/restorable pages (7,20,32); caller validates after clearing saved state. S−1: no destructive effect in this component, but Start Fresh semantics are only as safe as caller. M−1: no separate invalid/restoring state. P−2: Session label does not clarify layout-only restore, and no savedAt context; large-text two-button layout unverified. V−9: no inspected interaction/accessibility assertions. No grade for visual appearance was inferred from code.

### `ios/FastBrowserv4/Features/Windows/RestoringSessionOverlay.swift`

- Coverage: **full-read-assessed**; 46 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **82.0/100**. Applicable maximum: 100; C 29/30, S 20/20, M 14/15, R 12/15, P 6/10, V 1/10.
- Strengths: Clear non-error status label, compact variant, decorative sweep disables hit testing, explicit accessibility label (23–44).
- Deductions and revision basis: C−1: onAppear sets sweep to final state with no reset lifecycle (38–41); reappearance behavior untested. M−1: hardcoded animation/text sizes. R−3: perpetual blur/gradient animation per held tile without Reduce Motion branch. P−4: compact text uses 8-point fixed size and no scaled metric (30–32); accessibility grouping of decorative content is unverified. V−9: no rendered/motion/VoiceOver assertions. No fabricated security responsibility applied to this status-only view.

### `ios/FastBrowserv4/Features/Windows/SessionCarry.swift`

- Coverage: **full-read-assessed**; 121 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **89.0/100**. Applicable maximum: 100; C 27/30, S 17/20, M 14/15, R 15/15, P 9/10, V 7/10.
- Strengths: Pure Sendable job planning, deterministic lane order, explicit empty/single cases and no self-target in grid jobs; SessionCloneTests 26–215 directly exercises main transitions and lane separation.
- Deductions and revision basis: C−3/S−3: clone-off legacy branch assigns an external donor to the first window without host/lane matching (77–81), unlike clone-all branch. This is deliberate documented behavior, but the public never-cross-lanes promise (13–15) is not universal. M−1: trusts unique/sorted window indices and only site IDs 0/1. P−1: normalized host identity is site policy, not origin/cookie-security identity (109–120). V−3: no tests for clone-off mismatched donor or invalid lane/index inputs. No WebKit obligations imposed on pure planning.

### `ios/FastBrowserv4/Features/Windows/SessionCloneLoadTiming.swift`

- Coverage: **full-read-assessed**; 36 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **90.0/100**. Applicable maximum: 100; C 29/30, S 18/20, M 14/15, R 15/15, P 8/10, V 6/10.
- Strengths: Closed Sendable enum and safe fallback for unknown saved values; labels distinguish wait from load-now; two direct saved-value tests exist (31–35; SessionCloneTests 280–294).
- Deductions and revision basis: C−1: no source-level defect in enum parsing found; deduction for tests not covering unknown persisted raw values. S−2/P−2: detail promises signed-in/load-once semantics (25) while SessionCloneService watchdog can release unseeded and storage restoration can reload again. M−1: standard UserDefaults hardwired. V−4: tests share one mutable key and do not cover actual wait/load behavior. This scores policy/presentation responsibility, not networking owned elsewhere.

### `ios/FastBrowserv4/Features/Windows/SessionCloneService.swift`

- Coverage: **full-read-assessed**; 233 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **59.0/100**. Applicable maximum: 100; C 18/30, S 10/20, M 11/15, R 10/15, P 8/10, V 2/10.
- Strengths: Explicit per-pass generation, weak watchdog task, rendered-store preference, and disabled-window guards; timeout releases held UI (107–141,154–155,190–207,223–231).
- Deductions and revision basis: C−12/S−10: cancelHolds returns without advancing generation if no holds exist (82–89), notably loadThenRefresh; seed awaits an uncancellable cookie loop and then uses session.storeID even if changed (153–177; transfer 122–130). finish generation guard only protects load release, not writes already dispatched. Verification compares cookie names, not values/path/attributes or restored storage (160–171), and storage-only clones are reported as nothing to clone by BrowserViewModel 789–791. M−4: singleton lifetime and unused run timing parameter (105). R−5: watchdog releases UI but does not terminate hung capture/seed; no Task cancellation checks. P−2: report naming/verification promises exceed evidence. V−8: SessionCloneTests does not call run/cancelHolds/seed. F13 is a static cancellation defect with unexecuted interleavings.

### `ios/FastBrowserv4/Features/Windows/SessionFileDocument.swift`

- Coverage: **full-read-assessed**; 24 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **77.0/100**. Applicable maximum: 100; C 26/30, S 14/20, M 14/15, R 13/15, P 9/10, V 1/10.
- Strengths: Native FileDocument with explicit JSON types and byte-preserving FileWrapper write (7–22), no string interpolation or ad hoc URL access.
- Deductions and revision basis: C−4: a non-regular file silently becomes empty Data instead of a readable error (17–18). S−6: wrapper exports raw session cookies/storage as plaintext; upstream BrowserViewModel 929–938 supplies unencrypted JSON. Export is user-initiated, not an exfiltration finding. M−1: accepts arbitrary Data without declaring validated snapshot state. R−2: whole-file buffering with no local size limit. P−1: JSON extension differs from unused service fast6session constant. V−9: no inspected export/import round-trip or invalid-wrapper assertion. F12 hardening note, not a legal/compliance verdict.

### `ios/FastBrowserv4/Features/Windows/SessionTransferService.swift`

- Coverage: **full-read-assessed**; 206 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **55.0/100**. Applicable maximum: 100; C 17/30, S 7/20, M 11/15, R 10/15, P 7/10, V 3/10.
- Strengths: Uses explicit data-store identities, awaits cookie callbacks, serializes storage with JSON, and bounds injection to a matching host rather than every page (69–85,122–154). Cookie-signature helpers have pure assertions in SessionCloneTests.
- Deductions and revision basis: C−13/S−13: restore compares host only, not scheme/port, then injects without checking the executing document's origin (140–154; FollowLeader extension 1119–1131); errors are ignored and pending state is consumed before success. clearPending has no callers in the searched app. DTO omits HTTPOnly metadata (17–49); decode does not validate version, URL/origin agreement or size (196–198). Capture spans independent awaits without a document snapshot guard (69–80). M−4: cookie transfer, storage lifecycle and file format share a singleton. R−5: serial cookie writes and uncancellable callbacks; pending snapshots can remain indefinitely. P−3: cookie-name matching is not proof of values/storage fidelity. V−7: reviewed clone tests exercise sets/domain strings, not WebKit restore or cancellation. See F12/F13; actual cross-origin disclosure was not executed.

### `ios/FastBrowserv4/Features/Windows/WindowDiagnostics.swift`

- Coverage: **pending**; 155 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/WindowDiagnosticsOverlay.swift`

- Coverage: **full-read-assessed**; 143 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **78.0/100**. Applicable maximum: 100; C 26/30, S 17/20, M 13/15, R 15/15, P 6/10, V 1/10.
- Strengths: Native expansion button, textual verdicts alongside color, optional-sample state and noninteractive process strip (12–41,49–76,86–115,141). Expanded window measurement explicitly says estimated.
- Deductions and revision basis: C−4/S−3: compact badge omits estimate qualifier and never displays sample/report timestamp, so old estimates/PASS can appear current (79–93). The display cannot establish isolation or memory-leak freedom. M−2: duplicate verdict-label switches and literal palette. P−4: 7–10-point fixed fonts, no guaranteed44-point expansion target or expanded accessibility state, process strip uses FREE for process-available bytes rather than demonstrated system-wide free memory (21–36,131–135). V−9: no matched UI state/accessibility assertions. Underlying diagnostic semantics require separate service/evaluator review; no measurement or visual check performed.

### `ios/FastBrowserv4/Features/Windows/WindowDiagnosticsService.swift`

- Coverage: **pending**; 423 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/WindowGridSize.swift`

- Coverage: **pending**; 49 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4/Features/Windows/WindowLeakCheckEvaluator.swift`

- Coverage: **pending**; 196 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4Tests/AIFeaturesTests.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 269 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Meaningful assertions cover local/OCR/AI decisions, confidence thresholds, routing order and vision-consent predicates (9–210).
- Recorded deductions/risks (unfinalized): C−7/S−7: password privacy test only checks a benign prompt lacks the literal word password (129–141), not tainted URL/OCR/image data. M−2: assumptions span many subsystems. R−1: shared settings/singleton mutation (216–227) not isolated. P−2: test name promises budget reset but no budget is consumed; session test proves distinct IDs, not cookie/storage isolation (232–267). V−5: no asynchronous routing, HTTP failures, cancellation or injected JS assertion. Scores assess test quality, not whether tests passed.

### `ios/FastBrowserv4Tests/AuditFixTests.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 137 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Direct controller focus regression assertions and pure progress/backfill/password-merge cases; generator length/empty-alphabet cases (18–135).
- Recorded deductions/risks (unfinalized): C−5: limited edge coverage for negative/mismatched progress and invalid generation length. S−5: no storage failure or import transaction assertion despite import-related scope. M−2: unrelated regressions grouped without isolated service fixtures. R−3: real controller creation for focus checks may own resources; no explicit teardown (20–48). P−2: RNG test assumes entropy succeeds and cannot inject failure. V−5: generator tests miss statistical mapping bias; controller assertions do not navigate WebKit. No test run performed.

### `ios/FastBrowserv4Tests/AuditFixTests2.swift`

- Coverage: **pending**; 184 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4Tests/CardAutofillTests.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 618 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments-continuation.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Direct helper tests cover assignment, negative/stale offsets, false-positive field names, substitution, summary wording, formatting and layout bounds; uses meaningful production functions rather than only mirrored constants. Complete bounded read 1–220,221–460,461–618; no execution.
- Recorded deductions/risks (unfinalized): C−4/S−5: password exclusion fixture omits conflicting card autocomplete (247–251), no OTP fixture, no segmented retry/readback/actual JS, no failed Keychain/model transaction. Filled=found reporting tests never include failed-write fields (366–406). M−2: card and unrelated layout regressions combined. R−1: date fixture uses Calendar.current with fallback Date (423–428). P−2: names 'every field from same card' prove one pure payload substitution, not asynchronous assignment consistency. V−3: no DOM-origin, cancellation, hostile metadata, invalid calendar or pasted four-digit expiry cases. Useful pure tests credited without claiming real checkout coverage.

### `ios/FastBrowserv4Tests/CockpitRegressionTests.swift`

- Coverage: **full-read-assessed**; 113 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **83.0/100**. Applicable maximum: 100; C 26/30, S 16/20, M 13/15, R 12/15, P 9/10, V 7/10.
- Strengths: Direct pure duration ordering/clamp/math assertions and actual controller freeze/stop calls (11–103), not merely repeated constants. stopClearsFrozenWindows exposes a static implementation mismatch: setSessionFrozen creates no continuation, while stop clears only frozen windows found in the continuation dictionary (QuadController 661–665,738–746). This is credit to the test, not proof it has been run.
- Deductions and revision basis: C−4: cross-credential helper test omits both-empty IDs and actual async runner ownership; clamps omit nonfinite inputs (55–81). S−4: flags changing on stop do not demonstrate pending fill cancellation/secret cleanup. M−2/R−3: real controllers without explicit cleanup and global SpeedProfile persistence left at normal instead of prior state (87–110). P−1: profile persistence scenario can race another shared-defaults test. V−3: no navigating/paused continuation, active watchdog or late callback integration. See F16 for the source-versus-assertion contradiction. Tests were read only, not executed.

### `ios/FastBrowserv4Tests/FollowLeaderLayoutTests.swift`

- Coverage: **pending**; 136 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4Tests/FollowLeaderMirrorTests.swift`

- Coverage: **pending**; 397 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4Tests/FollowLeaderUnbreakableTests.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 449 logical lines.
- Previous score: 90/100 (provisional).
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Good deterministic coverage of FIFO preservation, repair splicing, commit classification, duplicate suppression, capacity, filters, and timing relationships (48–449).
- Recorded deductions/risks (unfinalized): C−5/S−7: privacy fixtures set benign labels and only check action.value omission (249–297), missing recorder hint.text leakage F3; settlement tests hand-construct outcomes rather than proving event delivery. M−1: helper omits key metadata that matters for privacy (20–33). P−2: broad 'unbreakable' framing exceeds pure value tests. V−4: no end-to-end recorder→bridge→ledger or retry side-effect test. Revised down without discounting genuinely useful bookkeeping assertions.

### `ios/FastBrowserv4Tests/InstantFillTests.swift`

- Coverage: **pending**; 238 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4Tests/LayoutFollowFixTests.swift`

- Coverage: **pending**; 112 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4Tests/RunSafetyTests.swift`

- Coverage: **full-read-assessed**; 236 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **83.0/100**. Applicable maximum: 100; C 27/30, S 15/20, M 13/15, R 12/15, P 9/10, V 7/10.
- Strengths: Actual in-memory SwiftData service calls check domain scoping and terminal counts; meaningful queue partition conservation/empty cases and quarantine flag/idempotence/keep/delete assertions (27–235).
- Deductions and revision basis: C−3: no test replacing passwords after terminal historical attempts (F16), duplicate tuple or review status edge. S−5: confirmDelete test never seeds a Keychain password or injects failure (207–218), so row disappearance does not prove secure deletion/rollback. M−2/R−3: shared standard-default singleton state and global flaggedThisRun reset can interfere across parallel tests despite UUID fixture IDs (158–235). P−1: Keep test checks blocker flag, not actual subsequent queue inclusion with terminal history. V−3: no origin/async runner/screenshot ownership or failed storage mutation assertions. Tests read only; no pass/fail execution claim.

### `ios/FastBrowserv4Tests/SessionCloneTests.swift`

- Coverage: **full-read-assessed**; 295 logical lines.
- Previous score: unavailable; not inferred.
- Revised static score: **79.0/100**. Applicable maximum: 100; C 25/30, S 14/20, M 13/15, R 13/15, P 8/10, V 6/10.
- Strengths: Meaningful pure planner assertions cover empty grids, single/grid transitions, lane routing and disabled center exclusion; real cookie-domain/signature helpers are exercised (26–265).
- Deductions and revision basis: C−5: missingCookieFailsVerification independently calls Set.isSubset rather than the clone service (248–265), so cannot detect broken service verification. S−6: no full-origin restore, tainted import, stale generation, cookie-value or HTTPOnly assertions. M−2/R−2: two tests mutate the same standard UserDefaults key without isolation/restoring previous value (280–294); parallel ordering risk. P−2: clone-verification heading exceeds actual integration coverage. V−4: no run/hold/watchdog execution or WebKit interaction is asserted. This is source quality, not a test-run result.

### `ios/FastBrowserv4Tests/VaultSortTests.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 203 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Asserts real ordering and tie-breakers for all options, leading-www behavior, and shared domain normalization (30–191).
- Recorded deductions/risks (unfinalized): C−2: no empty/single/duplicate identity or Unicode ordering edges. S−4: delete/move section only constructs a result (195–201); does not test failure preservation promised by callers. M−1: date defaults use Date though relative comparisons remain deterministic in current fixtures. P−1: titles may overstate bulk-operation coverage. V−4: no ModelContext/Keychain transaction assertions; not a UI grouping invalidation test. Tests were read, not run.

### `ios/FastBrowserv4Tests/WindowDiagnosticsTests.swift`

- Coverage: **pending**; 130 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4Tests/WindowLayoutTests.swift`

- Coverage: **pending**; 287 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.
- Strengths/deductions: not finalized; inventing them would misrepresent coverage.

### `ios/FastBrowserv4UITests/FastBrowserv4UITests.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 41 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Native XCTest launch path, stop-on-failure setup, and launch metric (12–16,25–39).
- Recorded deductions/risks (unfinalized): C−22/S−15: testExample has no app-state or behavior assertions, so lock, browsing, persistence and failure paths are unverified. M−4: untouched template setup/teardown and generic test name. R−3: launch metric has no project-specific baseline/threshold in this source. P−2: no deterministic initial state. V−9: launch-only smoke/performance scaffolding is not feature verification. No execution result claimed.

### `ios/FastBrowserv4UITests/FastBrowserv4UITestsLaunchTests.swift`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 33 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: Captures and retains a launch screenshot across target UI configurations; uses native XCTest and stop-on-failure.
- Recorded deductions/risks (unfinalized): C−18/S−13: screenshot is captured immediately after launch without asserting unlocked/content-ready/error states (21–31). M−3: template-only scenario. R−3: retained attachment per configuration without a focused readiness gate. P−1: generic launch label. V−8: screenshot capture is evidence collection, not visual comparison or interaction verification. Narrow screenshot purpose receives credit; no pass claim.

### `rork.json`

- Coverage: **saved-assessment-full-read-confirmation-pending**; 14 logical lines.
- Previous score: unavailable; not inferred.
- Revised score: **WITHHELD**. Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.
- Retained evidence source: `assessments.json`; strengths and deductions require final whole-file confirmation, not an estimated grade.
- Observed strengths: One Swift app at existing ios path; display name and bundle ID match project build settings (5–10). No secrets or unused registrations.
- Recorded deductions/risks (unfinalized): V−2: schema URL and reference consistency inspected, not remotely validated. Runtime/resource category R is not applicable; no deductions for lacking UI, retries or tests belonging elsewhere.

## What remains before the approved audit is complete

- Recover/confirm complete reads for the original unconfirmed assessments; finalize task-reported reads and all pending sources/tests.
- Complete cross-file journeys in the remaining browser/core/multi-window/card/automation code and associated test assertions.
- Finish privacy/API usage classification and configuration evidence before any compliance conclusion.
- Recompute all area/overall grades only when coverage is complete; keep major risk gates visible independently of arithmetic.
- No app edits, builds, tests or releases are authorized by this static-only scope. Runtime, performance and failure-injection validation remain explicitly unperformed.
