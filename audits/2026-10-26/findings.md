# Static audit findings and confidence

**Status: evidence checkpoint, not a completed whole-project audit.** Full-file coverage and scoring status are in [report.md](report.md) and [inventory.json](inventory.json). Findings may be established from an inspected cross-file path even when the containing large file is not yet eligible for a whole-file grade.

No app code was changed or executed. No build, test, device interaction, exploit, network request, release or compliance check was performed. “Confirmed” below means an observable implementation property or a deterministic code-path contradiction, not a reproduced incident. “Risk” means an outcome depends on timing, input, environment or an unverified external behavior.

Paths below are relative to `ios/FastBrowserv4/`, except tests, which are explicitly prefixed `ios/FastBrowserv4Tests/`. Line numbers refer to the source hashes captured in inventory.json.

## Priority order

- **Address before treating credential handling as dependable:** F1 authentication state; F2 AI fill target binding; F3 secret-bearing ledger metadata; F4 card/OTP confusion; F6/F10 persistence consistency; F12 session origin binding; F18 card autofill targeting.
- **High operational risk:** F5 segmented-card retry; F13 clone cancellation/fidelity; F14 cross-owner screenshot deletion; F16 run-resume/freeze state.
- **Medium or context-dependent risk:** F7 URL construction; F8 biased password mapping; F11 import fidelity; F15 password fingerprints; F17 spreadsheet export interpretation.
- **Confidence limitation across all areas:** F9 verification gaps. Existing good pure/unit assertions receive credit; no assertion execution is claimed.

These priorities are not a vulnerability severity certification. No average should hide a serious authentication, privacy or data-loss defect.

## F1 — Authentication can fail open and a stale completion can unlock again

**Priority: high. Confidence: confirmed branches; device consequences untested.**

- `Features/Vault/BiometricService.swift:24–31` sets unlocked for every `canEvaluatePolicy(.deviceOwnerAuthentication)` failure, without inspecting the error. The comment's no-passcode rationale does not limit the branch to that case.
- `BiometricService.swift:34–48` lets an outstanding evaluation set unlocked after `lock()`; no authentication epoch or context invalidation binds completion to the current scene state.
- `ContentView.swift:11–30` leaves the browser hierarchy mounted and locks on background. `DesignSystem/LockScreenView.swift:78–89` launches an unretained authentication Task.
- **Consequence:** a failure class other than the intentionally permitted no-passcode state takes the same unlock path; stale completion can overwrite a later lock.
- **Limits/counterevidence:** device-owner authentication supports passcode fallback; the lock cover is opaque. Background snapshots, sheet ordering and accessibility exposure have not been demonstrated, and no claim of a successful physical-device bypass is made.
- **Remediation direction, not implemented:** explicitly distinguish permitted unprotected-device policy, fail closed for other errors, and invalidate/epoch-bind pending authentication.

## F2 — AI healing is not bound to the document/attempt that requested it

**Priority: high. Confidence: missing checks confirmed; navigation/cancellation interleaving untested.**

- `Features/Automation/FillHealerEngine.swift:212–311` traverses outline → AI response → selector probe → refill without revalidating document, origin and attempt across these awaits.
- Its password probe accepts text inputs containing `pass` (`150–159`); submit probe accepts any nonempty tag (`163–166`), weaker than proving the intended actionable control.
- Single-runner caller: `Features/Browsing/BrowserViewModel.swift:1929–1976`; Stop changes generation and clears secrets at `1714–1743`, but the post-healer return lacks an equivalent immediate attempt guard before the subsequent submit path.
- Grid-runner caller: `Features/Windows/QuadController.swift:2003–2032` has the related gap.
- **Consequence:** delayed repair may act on a replacement document or superseded attempt. Static inspection alone does not establish that any password reached a wrong origin.
- **Counterevidence:** retry budget, captcha/lockout refusal and selector probes exist. `ios/FastBrowserv4Tests/AIFeaturesTests.swift:216–227` resets an empty budget twice; it does not consume/exhaust the budget or exercise navigation during repair.
- **Direction:** capture and check document/origin/attempt identity after every asynchronous boundary, with cancellation propagated into page work.

## F3 — Follow Leader metadata can carry a field value into the visible ledger

**Priority: high. Confidence: confirmed data path.**

- `Core/JavaScriptInjectionService+FollowLeader.swift:78–98`: `hintFor` derives `text` using `el.innerText || el.value || g('value')`; the constructed action retains that hint.
- `Features/Windows/FollowLeaderAction.swift:247–250` trusts `hint.text` as a described name. `91–115` embeds the name in `ledgerSummary`.
- `QuadController.swift:1124–1129` records the summary; `FollowLeaderLedgerView.swift:166,224` renders/speaks it. `FollowLeaderLedger.swift:10–12` claims the ledger contains no values, but accepts an arbitrary summary string.
- **Consequence:** a field's value can be relabelled as metadata and escape the direct action-value omission. This is not merely hypothetical logging of an unused string: the summary reaches a presentation path.
- **Important counterexample:** recorder `:448–463` suppresses individual key events for recognized sensitive fields. This report does **not** claim all password/card keystrokes are logged.
- **Verification gap:** `ios/FastBrowserv4Tests/FollowLeaderUnbreakableTests.swift:249–297` uses benign labels and checks direct value omission, not tainted metadata flowing through the recorder.
- **Direction:** construct safe labels independently of editable values; protect the summary boundary and test the actual recorder-to-ledger path.

## F4 — A generic verification-code field can be classified as card security code

**Priority: high. Confidence: confirmed classification/substitution path; page interaction untested.**

- `Features/Cards/CardFieldKind.swift:69` accepts generic `verificationcode`; `one-time-code` does not veto that heuristic.
- Substitution at `:158–159,180–184` uses the assigned card's security code. Exact card autocomplete matching at `:26–28` runs before the password-input exclusion.
- `Features/Cards/JavaScriptInjectionService+CardFill.swift:163` repeats the broad code heuristic.
- **Consequence:** OTP and card CVV concepts are not reliably separated; conflicting autocomplete/type metadata can bypass a safety guard.
- **Counterevidence:** many normal card tokens and negative cases are handled. Reviewed `ios/FastBrowserv4Tests/CardAutofillTests.swift:174–265` does not cover OTP or conflicting token/type input.
- **Direction:** reject OTP/password contexts before fallback matching; align native and JavaScript classification and test conflicts.

## F5 — Card fill's retry does not preserve segmented PAN semantics

**Priority: high operational. Confidence: confirmed write logic; actual site responses untested.**

- `JavaScriptInjectionService+CardFill.swift:318–336` splits the card number across short number inputs on the first pass.
- Retry at `:390–408` instead assigns the full PAN to each of those short number fields. Page handlers may reject, truncate or reformat it; their actual behavior has not been executed.
- `:233–243` counts writes as filled without post-handler readback; `:423` can accumulate retry writes in a way that makes found/filled counts misleading.
- The digit-only equality shortcut at `:240` applies to every input kind. Different holder names containing the same nonempty digits can therefore be treated as already correct; this is a contrived-input robustness example, not a claim that ordinary alphabetic names all compare equal.
- `Features/Cards/CardFillService.swift:18–42` dispatches page work before checking cancellation; timeout/cancellation does not stop an in-page script, and cancellation does not settle the local callback latch.
- **Direction:** share one segmentation policy across passes, verify DOM readback, and distinguish native timeout from guaranteed no further writes.

## F6 — Credential/review operations are not atomic across secure and model storage

**Priority: high. Confidence: confirmed error-handling/order defects; storage failures not induced.**

- `Features/Vault/CredentialFormView.swift:113–124` ignores both secure-write and model-save results and dismisses.
- `VaultViewModel.swift:62–74` deletes the secret before saving the metadata deletion; rollback cannot recreate a deleted secret. Bulk exclusion context changes can also roll back with a later failure (`105–117`).
- `CredentialDetailView.swift:240–260` updates the secret before the model save; only metadata rolls back. Error copy at `263–276` promises preservation more strongly than this sequence supports.
- `ImportCredentialsView.swift:375–400` inserts model metadata before secure success, ignores final save failure and returns success-shaped counts. `KeychainService.swift:70–79,93–96` collapses missing, read error and corrupt payload into empty values, unsafe for read/merge/rewrite callers.
- `VaultView.swift:400–402` immediately performs destructive bulk exclusion from a swipe, without the separate bulk-move confirmation.
- **Additional directly reviewed path:** `Features/Runs/NeedsReviewStore.swift:63–70` ignores typed Keychain deletion outcome and model save failure, then drops the review item. `NeedsReviewView.swift:136–153` has no failure result to present.
- **Card-wallet extension:** `Features/Cards/CardVault.swift:168–179,193–206,231–238,267–273` can report successful add/update/duplicate after swallowing a model-save failure. Deletion ignores the typed secure-delete result (`209–215`). `CardFormView.swift:271–274` dismisses on success, while `CardsView.swift:150` promises secure deletion; edit-mode `onDelete` bypasses the separate confirmation (`80–81,473–476`).
- **Counterevidence:** Keychain device-only accessibility and typed deletion outcomes are real strengths; several UI deletion flows do ask for confirmation. Confirmation does not establish transaction success.
- **Direction:** explicit staged outcomes/compensation, retain actionable failed items, and make user-visible success reflect durable results.

## F7 — Search URL assembly and site-address validation disagree

**Priority: medium. Confidence: confirmed construction/validation mismatch.**

- `Features/Browsing/BrowserViewModel.swift:567–580` appends `q=` to a search base already ending in `?q=`, producing `q=q=…`; generic URL query encoding also differs from encoding a query item's value.
- `Features/Settings/AppSettingsView.swift:22–32` uses this search-capable resolver as web-address validation, so arbitrary words can become a search destination despite the site-address promise.
- **Limits:** no browser search request was sent; the exact remote search engine's interpretation is untested.
- **Direction:** construct query items explicitly and separate address validation from omnibox search behavior.

## F8 — Password generation uses a biased mapping

**Priority: medium. Confidence: confirmed arithmetic, not a statistical test.**

- `Features/Vault/PasswordGeneratorService.swift:12–15` has 26 uppercase + 26 lowercase + 10 digits + 26 symbols = **88** choices with all options enabled. The earlier checkpoint's 87 was corrected.
- `:33–35` maps each random byte by integer scaling. 256 is not divisible by 88: 80 indices receive three byte values and eight receive two. The `Unbiased` comment is false.
- **Do not overstate severity:** system CSPRNG usage and fail-empty handling are good; this is a modest distribution bias, not a claim that generated passwords collapse to one value or are trivially guessable.
- Negative service lengths are not guarded (`25`), but the current UI bounds length to 8…64. Strength is a length/composition heuristic (`41–56`), not an entropy proof.
- `PasswordGeneratorView.swift:51–57,87–92` permits option changes without invalidating an existing generated password; copy uses general pasteboard without expiry/local-only scope (`36–38`), a hardening opportunity.
- `ios/FastBrowserv4Tests/AuditFixTests.swift:118–135` checks length/empty options, not mapping or entropy failure.
- **Direction:** unbiased rejection sampling, clear password/options consistency and accurate strength wording.

## F9 — Test names and comments often promise more than their assertions verify

**Priority: cross-cutting confidence limitation. Confidence: confirmed inspected assertions.**

- Both files under `ios/FastBrowserv4UITests/` are launch/performance/screenshot scaffolding. They contain no meaningful lock, browser, persistence or error-flow assertions.
- `AIFeaturesTests.swift:129–141` checks a benign prompt for the literal word `password`, not tainted URLs/OCR/image data. `232–267` checks distinct constructor store IDs and a missing-store lookup, not isolated cookies/storage. It does not reset parked-session counters.
- `FollowLeaderUnbreakableTests.swift:249–297` misses secret-bearing labels (F3). Card test excerpts do not execute segmented retry JavaScript (F5).
- `SessionCloneTests.swift:248–265` demonstrates `Set.isSubset` over hand-built names, not real clone verification, cookie values, cancellation, holds or WebKit storage restoration. Its two defaults tests mutate the same standard key (`280–294`).
- `RunSafetyTests.swift:207–218` checks model deletion without first creating a stored Keychain password or injecting secure-storage failures.
- **Counterevidence:** sorting, lane planning, queue partition conservation, bookkeeping, timing and in-memory model predicates have useful direct assertions. `CockpitRegressionTests.swift:98–103` exposes a real source mismatch (F16); a meaningful test should not be penalized merely for catching a bug.
- **No tests were run.** Build success, if known historically, is not evidence that these current scenarios pass.

## F10 — AI key slot editing can lose keys or leave undeleted keys

**Priority: high. Confidence: confirmed limits/error handling; Security failures unexecuted.**

- `Features/Automation/LLMKeyVault.swift:53–62` only purges slots `0..<32` and ignores deletion errors, while `EditAIProviderView.swift:57–63` permits unlimited key additions.
- `EditAIProviderView.swift:156–171` reads survivors fallibly, deletes all slots, rewrites while ignoring failures, and updates the count anyway. Provider deletion also ignores purge/save results (`137–141`).
- `LLMKeyVault.swift:30–34` falls back from update to add after every update error, losing diagnostic fidelity. This is **not** evidence that a failed update overwrites an existing key.
- `OpenAIChatClient.swift:145–149` converts cancellation to a rotatable unreachable error; endpoint normalization differs for chat versus model listing.
- **Direction:** stable key identities, error-aware staged edits, complete purge accounting and preserved cancellation semantics.

## F11 — Import parsing can alter valid credential content

**Priority: medium/high data fidelity. Confidence: confirmed parser transformations.**

- `Features/Vault/CredentialImportService.swift:88–94,147–148,367–382` splits newline records before CSV parsing, removes quote characters including escaped quotes, and trims password whitespace.
- `:265–270` drops empty combo fields before finding login; preview/domain rejection differs at `276–281` versus `339–347`.
- **Consequence:** a valid quoted/multiline CSV password or significant surrounding whitespace may not survive import exactly; counts/preview can disagree with parsed persistence.
- **Counterevidence:** parsing is off-main-capable, domain normalization is shared, and password merging preserves ordinary order. Reviewed merge/normalization tests do not establish full CSV fidelity.
- **Direction:** record-aware CSV parsing and identical preview/import validation, preserving exact secret bytes unless the user explicitly requests normalization.

## F12 — Session storage restore checks a host, not a full origin

**Priority: high. Confidence: confirmed boundary defect; actual data disclosure unexecuted.**

- `Features/Windows/SessionTransferService.swift:140–154` compares only the lowercase URL hosts. Scheme and port are not compared. A snapshot from `https://example.com` can pass the same guard at `https://example.com:8443`, which is a different origin, without requiring plaintext HTTP.
- `Core/JavaScriptInjectionService+FollowLeader.swift:1119–1131` writes captured local/session storage into the executing page and checks no expected origin. Exceptions are swallowed; the script reports restored regardless.
- Pending storage is removed before successful injection; native callback ignores the error and reloads. `SessionTransferService.clearPending` is defined (`159–161`) but no call was found in the app-wide source search.
- Capture spans independent cookie and page-storage awaits (`69–80`), without document consistency check. Decode accepts any structurally compatible version/URLs/size (`196–198`).
- **Related fidelity/privacy notes:** cookie DTO intentionally omits HTTPOnly metadata (`17–49`). Session export is plaintext full-cookie-jar JSON (`190–193`; `SessionFileDocument.swift:21–22`; `BrowserViewModel.swift:929–938`). User-initiated portability is not covert exfiltration, and the audit does not assert a legal requirement to encrypt this format.
- **Direction:** compare complete normalized origins and validate again inside executing JS, require success before consuming pending state, invalidate obsolete pending storage, and validate imported snapshot semantics.

## F13 — Clone cancellation and “verified” status are weaker than advertised

**Priority: high operational. Confidence: confirmed logic; late-write interleavings untested.**

- `Features/Windows/SessionCloneService.swift:82–89` returns from `cancelHolds` before incrementing generation when there are no held sessions. This applies naturally to the load-now option. Browser exit invokes this method at `BrowserViewModel.swift:621`.
- `SessionCloneService.swift:153–177` awaits cookie application without intermediate pass/store identity validation. `SessionTransferService.swift:122–130` writes each cookie then queues storage for the supplied store ID; a superseded pass cannot cancel that loop.
- The guard in `finish` (`182–184`) protects later load release, not already dispatched writes. The 12-second watchdog releases UI but does not stop hung capture/seed work (`223–231`).
- Verification compares sets of cookie names (`160–171`), not values, domain/path identity, flags or actual restored storage. A stale cookie with the expected name is not proof of the desired session.
- **Counterevidence:** generations do stop many subsequent legs; the watchdog prevents held UI from waiting forever; rendered-view store preference is deliberate. These protections are valuable but incomplete.
- **Direction:** separate cancellation invalidation from holds, bind each pass to immutable target store identity, and report cookie/storage fidelity rather than name-only evidence.

## F14 — Result cleanup can delete parked-session thumbnails; asynchronous saves can orphan files

**Priority: high operational/data integrity. Confidence: confirmed ownership conflict; actual UI loss unexecuted.**

- `Features/Windows/ParkedSessionStore.swift:101–104` writes thumbnails through `ScreenshotStorage.save` into the same directory as attempt screenshots.
- `Features/Runs/AttemptTrackingService.swift:196–205` invokes `ScreenshotStorage.deleteAll` when clearing results. `ScreenshotStorage.swift:127–134` removes every file in that directory, not only files belonging to attempt rows.
- Results UI invokes this path at `ResultsView.swift:112`; parked metadata is not removed, so its thumbnail filenames can point at deleted files.
- `ParkedSessionStore.swift:90–109,115–129` ignores save errors; its asynchronous thumbnail task can complete after forgetting the row, leaving an unreferenced file or a late metadata update.
- `ScreenshotStorage.swift:98–105` also caches thumbnails by filename only, ignoring requested dimensions; async loads can repopulate cache after deletion.
- **Direction:** explicit ownership/reference-aware cleanup and cancellation/identity checks before attaching asynchronous media. Do not delete a shared directory as a synonym for deleting one feature's records.

## F15 — Password fingerprints are offline verifiers if result metadata is obtained

**Priority: medium, threat-model dependent. Confidence: confirmed algorithm/storage; no unauthorized access demonstrated.**

- `Features/Runs/ScreenshotStorage.swift:140–144` computes unsalted SHA-256 and retains 16 hexadecimal characters (64 bits).
- `AttemptRecord.swift:17–19` stores that value; `AttemptTrackingService.swift:84,112–120` constructs it from each attempted password.
- **Consequence:** someone who already obtains the result database can compare guesses offline, particularly for weak/reused passwords. Hashing is not equivalent to eliminating secret-derived material from metadata.
- **Counterevidence/limits:** this is not plaintext password storage; device/data protections still matter. The exported Results DTO omits these hashes. No extraction, guessing or compromise was attempted.
- **Direction:** evaluate a device-keyed fingerprint with an explicit migration/rotation strategy, or another identifier that does not expose a reusable offline verifier. Keep at-rest and deletion guarantees explicit.

## F16 — Resume/keep decisions and frozen-state cleanup contradict intended behavior

**Priority: high operational. Confidence: deterministic source defects, not executed tests.**

- `Features/Runs/AttemptTrackingService.swift:60–62` compares the count of historic failed/disabled hashes with the current number of passwords. It does not compare membership of the current password list. A replaced password list of the same length can be treated as already exhausted.
- `NeedsReviewStore.swift:53–57` clears the permanent block on Keep but leaves terminal attempt rows that can independently cause queue skipping. `RunSafetyTests.swift:187–203` only checks the flag, not a subsequent run with terminal history. Actual end-to-end repeat-run outcome remains to be verified because runners have other restart logic.
- `Features/Windows/QuadController.swift:738–746` sets `isRCRFrozen` without creating a continuation. `stopQuadRCR` clears frozen state only for indices present in `freezeContinuations` (`661–665`), not every frozen session.
- `ios/FastBrowserv4Tests/CockpitRegressionTests.swift:98–103` freezes an idle session then expects Stop to unfreeze it. On the inspected synchronous path, the continuation map stays empty and that assertion contradicts the implementation. **This predicts an assertion failure; it is not a test-run result.**
- **Direction:** derive completion from current secret identities, reconcile Keep with all skip sources, and reset every frozen session independently of suspended continuations.

## F17 — CSV export is not safe against spreadsheet interpretation and misses carriage-return quoting

**Priority: medium/context dependent. Confidence: confirmed export bytes; external spreadsheet behavior untested.**

- `Features/Runs/ResultsView.swift:153–175` serializes user-controlled username/domain and AI/page-derived reason/URL fields, quoting only comma, double quote or newline.
- A value beginning with a spreadsheet formula marker can remain a formula when a user opens the export in software that evaluates CSV cells. CSV double-quoting alone is not a general formula-safety defense. No payload was opened in a spreadsheet.
- A standalone carriage return does not trigger quoting at `173`, which is a separate record-fidelity gap.
- JSON encoding failure produces empty Data (`191–210`); exporter completion ignores errors (`124–129`). The UI can therefore provide an empty/failed export without actionable feedback.
- **Counterevidence:** users initiate export, filters scope it, and plaintext passwords/fingerprints are omitted. No network export or covert upload is present in this reviewed path.
- **Direction:** offer spreadsheet-safe serialization with explicit treatment of formula-leading values and correct CSV record escaping; surface encoding/export errors.

## F18 — Armed card fill is not origin-bound, and its success summary is overstated

**Priority: high for sensitive-data targeting; operational for reporting. Confidence: confirmed missing guards and reporting branches; page disclosure unexecuted.**

- `Features/Cards/CardVault.swift:35–50` persists the armed state. `QuadController+Cards.swift:108–124` waits 600ms then resolves a session by index, without binding the request to the original navigation, store or origin. The later check omits disabled state. The caller is `Features/Windows/QuadBrowserView.swift:171`.
- The armed path relies on card-field heuristics, not an explicit site allowlist or fresh per-origin confirmation. A page claiming to have checkout fields is enough to reach the fill service; F4/F5 describe classification/write weaknesses. This is separate from the user's intentional manual Fill action.
- `QuadController+Cards.swift:89–99` updates session feedback after the asynchronous call without document/store identity validation. Both manual entry points in `BrowserViewModel+Cards.swift:32–41,50–67` launch unretained Tasks, permitting overlap across presses or navigation. Root locking does not itself cancel those tasks.
- `CardFillSummary.toastMessage` says “Filled” from `windowsWithFields` and `found`, not verified `filled` (`QuadController+Cards.swift:167–176`); already-correct values may reasonably count as success, but failed setters still count as found, so those outcomes are not distinguished. Grid `windows` counts every task result, including no-webview (`69`).
- `CardsView.swift:95` says details are “never sent anywhere,” although intended use passes PAN/CVV to page scripts. No covert upload is alleged; user-facing privacy copy should distinguish local storage from intentional disclosure to chosen sites.
- **Counterevidence:** autofill is opt-in, the UI has an armed indicator, secrets are stored separately in Keychain, and manual fill is a user request. This audit did not navigate a malicious page or demonstrate card exfiltration.
- **Direction:** bind each fill to a specific live origin/document/store and current consent, cancel superseded requests, use conservative card classification, and report verified success, skips, timeouts and errors distinctly.

## Explicitly unproven or out of scope

- No claim that HTTP requests actually bypass ATS; no inspected ATS exception establishes that.
- No automatic compliance finding solely for missing privacy manifest, CVV storage, managed signing or page-world JavaScript. Required-reason API/privacy classification remains unfinished.
- No proof that distinct store UUIDs or process-pool objects imply process-level/session isolation in every WebKit condition.
- No measured frame rates, memory leaks, visual overflow, contrast ratios, Dynamic Type or VoiceOver behavior; those deductions are source-based risks and missing verification, not observed device results.
- No current overall grade. Partial source review, historical build facts and launch-only test scaffolding cannot support one.
