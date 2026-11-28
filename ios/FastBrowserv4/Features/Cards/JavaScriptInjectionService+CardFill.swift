import Foundation

/// Result of one card fill inside one window.
nonisolated struct CardFillOutcome: Equatable, Sendable {
    /// Card fields the page exposed.
    var found: Int
    /// Fields written by this fill. Lower than `found` when a box already
    /// held the right value, which is a success, not a miss.
    var filled: Int
    /// Fields whose value was read back after the page's own handlers ran
    /// and matched the card. `nil` when the fields disappeared before they
    /// could be read back (for example, the page moved on), so success can
    /// be neither confirmed nor ruled out.
    var verified: Int?
    var reason: String

    var didFindFields: Bool { found > 0 }

    /// Every found field was confirmed to hold the card's value.
    var isVerifiedComplete: Bool {
        guard found > 0, let verified else { return false }
        return verified >= found
    }

    /// The native side stopped waiting, but the in-page script may still be
    /// running and could still write. Reported differently from a failure.
    var timedOut: Bool { reason == "timeout" }
    var wasCancelled: Bool { reason == "cancelled" }
    /// The fill never reached a page it was allowed to write into.
    var wasSkipped: Bool {
        ["no-webview", "no-card", "origin-changed", "not-allowed", "superseded"].contains(reason)
    }

    init(found: Int = 0, filled: Int = 0, verified: Int? = nil, reason: String = "") {
        self.found = found
        self.filled = filled
        self.verified = verified
        self.reason = reason
    }

    init(jsResult: Any?) {
        guard let dict = jsResult as? [String: Any] else {
            self.init(reason: "unreadable-result")
            return
        }
        func int(_ any: Any?) -> Int? {
            if let i = any as? Int { return i }
            if let d = any as? Double { return Int(d) }
            if let n = any as? NSNumber { return n.intValue }
            return nil
        }
        let verified = int(dict["verified"])
        self.init(
            found: max(0, int(dict["found"]) ?? 0),
            filled: max(0, int(dict["filled"]) ?? 0),
            verified: verified.map { max(0, $0) },
            reason: dict["reason"] as? String ?? ""
        )
    }

    /// Combines two passes. Verification stays known only when both sides
    /// were verified; otherwise it is unknown.
    static func + (lhs: CardFillOutcome, rhs: CardFillOutcome) -> CardFillOutcome {
        let verified: Int?
        if let l = lhs.verified, let r = rhs.verified { verified = l + r } else { verified = nil }
        return CardFillOutcome(
            found: lhs.found + rhs.found,
            filled: lhs.filled + rhs.filled,
            verified: verified,
            reason: lhs.reason.isEmpty ? rhs.reason : lhs.reason
        )
    }
}

extension JavaScriptInjectionService {

    /// Body for `callAsyncJavaScript`, called with two arguments: `card`,
    /// built from `CardFillPayload.jsArguments`, and `expectedOrigin`, the
    /// normalized origin the native side checked (empty to skip the check).
    ///
    /// Deliberately fills and nothing else. There is no click, no
    /// `form.submit()`, no synthesised Enter anywhere in here: putting a card
    /// number into a box and authorising a payment are two different
    /// decisions, and only one of them belongs to an autofill button.
    static func cardFillBody() -> String {
        """
        const c = card || {};
        const wantOrigin = (typeof expectedOrigin === 'string') ? expectedOrigin : '';

        const norm = (s) => ((s == null ? '' : '' + s)).trim().toLowerCase();
        const digits = (s) => ((s == null ? '' : '' + s)).replace(/[^0-9]/g, '');

        // The document can change between the native origin check and this
        // script running. Writing card details into whatever page happens to
        // be loaded now would defeat the check, so verify it here too.
        let here = '';
        try { here = String(location.origin || '').toLowerCase(); } catch (e) { here = ''; }
        if (wantOrigin && here !== wantOrigin) {
            return { ok: false, found: 0, filled: 0, verified: 0, reason: 'origin-changed' };
        }

        const vis = (el) => {
            try {
                if (!el) return false;
                if (el.disabled || el.readOnly) return false;
                if (window.__ffb_isVisible) return !!window.__ffb_isVisible(el);
                const r = el.getBoundingClientRect ? el.getBoundingClientRect() : null;
                if (r && (r.width > 0 || r.height > 0)) return true;
                return el.offsetParent !== null;
            } catch (e) { return false; }
        };

        // Real checkout forms nearly always live in an embedded payment
        // frame, so the top document alone is not enough. Cross-origin
        // frames throw on access and are skipped — unreachable by design.
        function collectDocs(doc, out, depth) {
            if (!doc || depth > 4 || out.length >= 40) return;
            let frames = [];
            try { frames = doc.querySelectorAll('iframe,frame'); } catch (e) { frames = []; }
            for (let i = 0; i < frames.length && out.length < 40; i++) {
                let child = null;
                try { child = frames[i].contentDocument; } catch (e) { child = null; }
                if (child && child.querySelector) {
                    out.push(child);
                    collectDocs(child, out, depth + 1);
                }
            }
        }

        function documents() {
            const docs = [document];
            collectDocs(document, docs, 0);
            return docs;
        }

        function labelText(el) {
            try {
                const doc = el.ownerDocument || document;
                if (el.id) {
                    const l = doc.querySelector('label[for="' + (window.CSS && CSS.escape ? CSS.escape(el.id) : el.id) + '"]');
                    if (l) return norm(l.textContent).slice(0, 80);
                }
                if (el.closest) {
                    const w = el.closest('label');
                    if (w) return norm(w.textContent).slice(0, 80);
                }
                // Some checkouts put the label in a sibling span rather than
                // a real <label>.
                const prev = el.previousElementSibling;
                if (prev && prev.textContent) return norm(prev.textContent).slice(0, 80);
            } catch (e) {}
            return '';
        }

        // Strips punctuation so card_number / card-number / cardNumber all
        // collapse to one haystack, matching the Swift classifier exactly.
        const flatten = (s) => norm(s).replace(/[^a-z0-9]/g, '');

        function autoTokens(el) {
            let raw = '';
            try { raw = norm(el.getAttribute('autocomplete') || el.autocomplete || ''); } catch (e) { raw = ''; }
            return raw ? raw.split(/\\s+/) : [];
        }

        function autoToken(tokens) {
            for (const t of tokens) {
                if (t === 'cc-number') return 'number';
                if (t === 'cc-exp') return 'exp';
                if (t === 'cc-exp-month') return 'month';
                if (t === 'cc-exp-year') return 'year';
                if (t === 'cc-csc') return 'cvv';
                if (t === 'cc-name' || t === 'cc-given-name' || t === 'cc-family-name') return 'name';
            }
            return null;
        }

        const CARD_CODE_WORDS = ['cvc', 'cvv', 'csc', 'securitycode', 'cardcode', 'cardverification'];
        // Mirrors CardFieldKind.mentionsOneTimeCode: login/verification code
        // prompts are vetoed before any card heuristic runs.
        const OTP_WORDS = ['onetime', 'otp', 'smscode', 'textcode', 'authcode', 'authenticationcode',
            '2fa', 'twofactor', 'mfa', 'totp', 'passcode', 'logincode', 'signincode',
            'emailcode', 'confirmationcode', 'verificationcode', 'verifycode'];

        function classify(el) {
            // Vetoes first — before exact autocomplete tokens — so conflicting
            // metadata (a password box claiming cc-csc, an OTP box called
            // "verification code") always fails safe.
            let type = '';
            try { type = norm(el.getAttribute('type') || el.type || ''); } catch (e) {}
            if (type === 'password' || type === 'search' || type === 'hidden' ||
                type === 'checkbox' || type === 'radio' || type === 'file') return null;
            const tokens = autoTokens(el);
            if (tokens.indexOf('one-time-code') >= 0) return null;

            const token = autoToken(tokens);
            if (token) return token;

            const tag = norm(el.tagName);
            const parts = [];
            try { parts.push(el.getAttribute('name') || ''); } catch (e) {}
            try { parts.push(el.getAttribute('id') || ''); } catch (e) {}
            try { parts.push(el.getAttribute('aria-label') || ''); } catch (e) {}
            try { parts.push(el.getAttribute('data-testid') || ''); } catch (e) {}
            if (tag !== 'select') {
                try { parts.push(el.getAttribute('placeholder') || ''); } catch (e) {}
            }
            parts.push(labelText(el));
            const text = flatten(parts.join(' '));
            if (!text) return null;

            const has = (list) => list.some((n) => text.indexOf(n) >= 0);
            const is = (list) => list.indexOf(text) >= 0;

            const cardCode = has(CARD_CODE_WORDS);
            if (!cardCode && has(OTP_WORDS)) return null;

            const cardContext = has(['card', 'credit', 'payment']);

            // Security code first: the phrase usually also contains "card",
            // which would otherwise drag it into the number branch. A generic
            // "verification code" only counts with explicit card context.
            if (cardCode) return 'cvv';
            if (cardContext && has(['verificationcode', 'verificationnumber'])) return 'cvv';

            const isExp = has(['exp', 'validthru', 'validuntil', 'goodthru']);
            const isMonth = has(['month', 'mm', 'mon']);
            const isYear = has(['year', 'yy', 'yr']);

            // "mm" and "mon" hide inside innocent words like "summary" and
            // "money". Writing an expiry month into one of those would be a
            // genuinely bad failure, so a bare month/year hint only counts
            // with expiry or card context, or as the whole field description.
            if (isExp) {
                if (isMonth && isYear) return 'exp';
                if (isMonth) return 'month';
                if (isYear) return 'year';
                return 'exp';
            }
            if (is(['mmyy', 'mmyyyy', 'monthyear'])) return 'exp';
            if (cardContext && isMonth && isYear) return 'exp';
            if (is(['mm', 'month']) || (cardContext && isMonth)) return 'month';
            if (is(['yy', 'yyyy', 'year']) || (cardContext && isYear)) return 'year';

            if (has(['cardholder', 'nameoncard', 'cardname', 'ccname', 'holdername', 'accountholder'])) return 'name';
            if (tag === 'select') return null;
            if (has(['cardnumber', 'ccnumber', 'creditcard', 'cardnum', 'ccnum', 'acctnum'])) return 'number';
            if (has(['card']) && has(['number', 'num'])) return 'number';
            return null;
        }

        function setNative(el, value) {
            try {
                const proto = el instanceof HTMLTextAreaElement
                    ? HTMLTextAreaElement.prototype
                    : (el instanceof HTMLSelectElement ? HTMLSelectElement.prototype : HTMLInputElement.prototype);
                const desc = Object.getOwnPropertyDescriptor(proto, 'value');
                if (desc && desc.set) { desc.set.call(el, value); } else { el.value = value; }
            } catch (e) {
                try { el.value = value; } catch (e2) { return false; }
            }
            return true;
        }

        // Sites that mask or reformat as you type only react to a realistic
        // event burst. A bare `Event('input')` carries no `inputType` or
        // `data` — exactly what an input-masking library keys its reformat
        // off. The trailing InputEvent supplies both properties.
        function fire(el, value) {
            const dispatch = (evt) => { try { el.dispatchEvent(evt); } catch (e) {} };
            try { el.focus({ preventScroll: true }); } catch (e) { try { el.focus(); } catch (e2) {} }
            try { dispatch(new KeyboardEvent('keydown', { bubbles: true })); } catch (e) { dispatch(new Event('keydown', { bubbles: true })); }
            dispatch(new Event('input', { bubbles: true }));
            try { dispatch(new KeyboardEvent('keyup', { bubbles: true })); } catch (e) { dispatch(new Event('keyup', { bubbles: true })); }
            dispatch(new Event('change', { bubbles: true }));
            try {
                dispatch(new InputEvent('input', {
                    bubbles: true,
                    cancelable: true,
                    inputType: 'insertText',
                    data: value == null ? null : ('' + value)
                }));
            } catch (e) {
                dispatch(new Event('input', { bubbles: true }));
            }
            try { dispatch(new FocusEvent('blur', { bubbles: true })); } catch (e) { dispatch(new Event('blur', { bubbles: true })); }
        }

        // Numeric kinds compare by digits so a site's own formatting
        // ("4242 4242 …", "12 / 27") still reads as correct. The name never
        // does: two different names containing the same digits are not equal.
        function inputMatches(el, value, numeric) {
            let current = '';
            try { current = '' + (el.value || ''); } catch (e) { return false; }
            if (norm(current) === norm(value)) return true;
            if (numeric) {
                const d = digits(value);
                return d.length > 0 && digits(current) === d;
            }
            return false;
        }

        function optionMatches(opt, cand) {
            if (!cand) return false;
            const wanted = norm(cand);
            const wantedNum = parseInt(digits(cand), 10);
            const v = norm(opt.value);
            const t = norm(opt.textContent);
            if (v === wanted || t === wanted) return true;
            return !isNaN(wantedNum) &&
                (parseInt(digits(v), 10) === wantedNum || parseInt(digits(t), 10) === wantedNum);
        }

        function selectMatches(el, candidates) {
            try {
                const opt = el.options && el.selectedIndex >= 0 ? el.options[el.selectedIndex] : null;
                if (!opt) return false;
                return candidates.some((cand) => optionMatches(opt, cand));
            } catch (e) { return false; }
        }

        function writeInput(el, value, numeric) {
            if (!value) return 'skip';
            // Already correct — leave it alone. Rewriting a good value would
            // restart the site's own formatting and validation for nothing.
            if (inputMatches(el, value, numeric)) return 'already';
            if (!setNative(el, value)) return 'fail';
            fire(el, value);
            return 'filled';
        }

        function writeSelect(el, candidates) {
            let options = [];
            try { options = Array.prototype.slice.call(el.options || []); } catch (e) { return 'fail'; }
            if (!options.length) return 'fail';
            for (const cand of candidates) {
                if (!cand) continue;
                for (let i = 0; i < options.length; i++) {
                    if (optionMatches(options[i], cand)) {
                        if (el.selectedIndex === i) return 'already';
                        try { el.selectedIndex = i; } catch (e) { return 'fail'; }
                        fire(el);
                        return 'filled';
                    }
                }
            }
            return 'fail';
        }

        function maxLen(el) {
            try {
                const n = parseInt(el.getAttribute('maxlength') || el.maxLength, 10);
                return (isNaN(n) || n <= 0) ? 0 : n;
            } catch (e) { return 0; }
        }

        // Value for a combined expiry box, matched to how much room it has:
        // a 4-character box wants MMYY, a 7-character one wants MM/YYYY.
        function expiryFor(el) {
            const m = maxLen(el);
            if (m === 4) return c.month + c.shortYear;
            if (m >= 7) return c.month + '/' + c.fullYear;
            return c.month + '/' + c.shortYear;
        }

        function yearFor(el) {
            const m = maxLen(el);
            if (m === 2) return c.shortYear;
            if (m >= 4) return c.fullYear;
            // No maxlength to go on: prefer what is already there, else short.
            let current = '';
            try { current = digits('' + (el.value || '')); } catch (e) {}
            return current.length > 2 ? c.fullYear : c.shortYear;
        }

        // One plan per document, used identically by every pass. Each entry
        // carries exactly the value its element should hold — including the
        // per-box chunk of a number split across several short boxes — so a
        // retry can never put the full number into a four-digit segment.
        function planDoc(doc) {
            let nodes = [];
            try { nodes = Array.prototype.slice.call(doc.querySelectorAll('input,select')); } catch (e) { nodes = []; }
            const fields = [];
            for (const el of nodes) {
                // One field throwing — a proxied getter, a custom element
                // that hasn't upgraded yet — must never take the whole
                // document's fields down with it.
                try {
                    if (!vis(el)) continue;
                    const kind = classify(el);
                    if (!kind) continue;
                    fields.push({ el: el, kind: kind, isSelect: norm(el.tagName) === 'select' });
                } catch (e) {}
            }
            if (!fields.length) return [];

            const numberFields = fields.filter((f) => f.kind === 'number' && !f.isSelect);
            const segmented = numberFields.length >= 3 &&
                numberFields.every((f) => { const m = maxLen(f.el); return m > 0 && m <= 6; });
            const chunks = new Map();
            if (segmented) {
                const all = digits(c.number);
                let cursor = 0;
                for (const f of numberFields) {
                    const size = maxLen(f.el) || 4;
                    chunks.set(f.el, all.slice(cursor, cursor + size));
                    cursor += size;
                }
            }

            const entries = [];
            for (const f of fields) {
                try {
                    const el = f.el;
                    const entry = { el: el, kind: f.kind, isSelect: f.isSelect, value: '', candidates: [], numeric: f.kind !== 'name' };
                    if (f.isSelect) {
                        if (f.kind === 'month') entry.candidates = [c.month, String(parseInt(c.month, 10))];
                        else if (f.kind === 'year') entry.candidates = [c.fullYear, c.shortYear];
                        else if (f.kind === 'exp') entry.candidates = [c.month + '/' + c.shortYear, c.month + '/' + c.fullYear, c.month + c.shortYear];
                        else if (f.kind === 'name') entry.candidates = [c.name];
                        else continue;
                    } else if (f.kind === 'number') {
                        entry.value = segmented ? (chunks.get(el) || '') : digits(c.number);
                    } else if (f.kind === 'cvv') {
                        entry.value = c.cvv;
                    } else if (f.kind === 'name') {
                        entry.value = c.name;
                    } else if (f.kind === 'month') {
                        entry.value = c.month;
                    } else if (f.kind === 'year') {
                        entry.value = yearFor(el);
                    } else if (f.kind === 'exp') {
                        entry.value = expiryFor(el);
                    }
                    entries.push(entry);
                } catch (e) {}
            }
            return entries;
        }

        function writeEntry(entry) {
            try {
                if (entry.isSelect) return writeSelect(entry.el, entry.candidates);
                return writeInput(entry.el, entry.value, entry.numeric);
            } catch (e) { return 'fail'; }
        }

        // An entry with nothing to write (a segment beyond the number's
        // length, an empty name) is neither a success nor a failure.
        function isEmptyEntry(entry) {
            return entry.isSelect ? !entry.candidates.some((x) => !!x) : !entry.value;
        }

        function entryMatches(entry) {
            if (entry.isSelect) return selectMatches(entry.el, entry.candidates);
            return inputMatches(entry.el, entry.value, entry.numeric);
        }

        const settle = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
        const written = new Set();
        let firstFound = 0;

        const docs = documents();

        // Pass 1 — write every planned field.
        for (const doc of docs) {
            for (const entry of planDoc(doc)) {
                if (isEmptyEntry(entry)) continue;
                firstFound += 1;
                if (writeEntry(entry) === 'filled') written.add(entry.el);
            }
        }

        if (firstFound === 0) {
            return { ok: true, found: 0, filled: 0, verified: 0, reason: 'no-card-fields' };
        }

        // A card number's own input event commonly triggers a brand-detection
        // pass that re-renders or briefly disables its siblings, orphaning the
        // nodes just written to. A short settle and one fresh, re-planned look
        // (never the stale entries) rescues anything the first pass missed.
        await settle(90);
        if (wantOrigin) {
            try { here = String(location.origin || '').toLowerCase(); } catch (e) { here = ''; }
            if (here !== wantOrigin) {
                return { ok: false, found: firstFound, filled: written.size, verified: null, reason: 'origin-changed' };
            }
        }
        for (const doc of documents()) {
            for (const entry of planDoc(doc)) {
                if (isEmptyEntry(entry) || entryMatches(entry)) continue;
                if (writeEntry(entry) === 'filled') written.add(entry.el);
            }
        }

        // Readback — after the page's handlers have had a moment, confirm
        // what each live field actually holds. A setter that "succeeded" but
        // was reformatted away or rejected counts as found, not verified.
        await settle(60);
        let liveFound = 0;
        let verified = 0;
        for (const doc of documents()) {
            for (const entry of planDoc(doc)) {
                if (isEmptyEntry(entry)) continue;
                liveFound += 1;
                if (entryMatches(entry)) verified += 1;
            }
        }

        // Focus is deliberately dropped at the end: leaving the caret parked
        // in a card box invites a stray keystroke into it.
        try { if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); } catch (e) {}

        if (liveFound === 0) {
            // The fields vanished (the page advanced or re-rendered them out
            // of view): nothing left to read back, so don't claim either way.
            return { ok: true, found: firstFound, filled: written.size, verified: null, reason: 'unverified' };
        }
        return { ok: true, found: liveFound, filled: written.size, verified: verified, reason: verified >= liveFound ? '' : 'partial' };
        """
    }
}
