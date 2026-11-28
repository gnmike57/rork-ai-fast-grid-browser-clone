# Merge decisions — Sitch AI Browser (union consolidation)

Generated 2026-11-28.

- Both backups (`v46f…`, `t8ip…`) are the same app **Sitch AI Browser**: 155 identical paths, 23 files with line-level divergence (10,274 differing lines).
- 3-way union merge used the pre-consolidation repo as ancestor. 39 conflict blocks accepted from t8ip where structurally safe; all merged files verified brace/paren/bracket balanced and free of lost v46f declarations.
- Both feature sets are present in `BrowserViewModel.swift`: `rcrCooldownRemaining=8`, `isRCRCaptchaPaused=8`, `rcrPostResponseDelay=4`, `coolingDown=3`, `rcrExtraSubmitsInFlight=12`, `needsPostBurnSettle=6`, `rcrQueueUsernames=6`, `rcrQueuePasswordCounts=7`.
- Applied 23/23 union files. Structural failures: none. Fresh-clone verification: 0 missing declarations from either backup, `git fsck` clean.
- `rork-ai-grid-fill-clone-clone` is a **different app** ("AI RECIPE FILL", only 4 generic paths shared) and was NOT merged into this repo.
- `rork-grid-multi-browserios-t8ips60e` remains as the full t8ip alternative snapshot.
- `ios/FastBrowserv4/Config.swift` exists locally from the pre-consolidation tag but is intentionally gitignored (`ios/.gitignore:34`, auto-generated at build time), so it is not part of the remote tree by design.
- Previous state preserved at tag `pre-consolidation-20261128`.
