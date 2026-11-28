#!/usr/bin/env python3
"""Reconcile static audit data only; never imports, builds, or executes app code."""
from collections import Counter, defaultdict
from hashlib import sha256
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent
WEIGHTS = [30, 20, 15, 15, 10, 10]
LABELS = ["C", "S", "M", "R", "P", "V"]
SKIP = {".git", "build", "DerivedData", ".build"}
EXCLUSIONS = {
    "ios/FastBrowserv4/Config.swift": "Generated environment material; counted in source inventory, not quality average; no values reproduced.",
    "ios/FastBrowserv4/Assets.xcassets/AppIcon.appiconset/icon.png": "Binary artwork; descriptor reviewed separately; pixels/design/dimensions excluded from code quality.",
    "PLAN.md": "Historical product planning document, not executable source or build/security configuration.",
}


def load(name):
    return json.loads((OUT / name).read_text())


paths = sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / "ios").rglob("*")
               if p.is_file() and not SKIP.intersection(p.relative_to(ROOT / "ios").parts))
paths += [".gitignore", "rork.json", "PLAN.md"]
paths = sorted(set(paths))
assert all((ROOT / p).is_file() for p in paths)
# Once captured, source identity is immutable for this dated audit. A rerun
# must not silently attach old judgments to changed source files.
prior_inventory = OUT / "inventory.json"
baseline = {}
if prior_inventory.exists():
    baseline = {item["path"]: item["sha256"] for item in load("inventory.json")["files"]}
    assert set(baseline) == set(paths), "Source inventory changed; re-review and start a new dated audit."
by_name = defaultdict(list)
for path in paths:
    by_name[Path(path).name].append(path)


def resolve(name, exact=False):
    if exact or "/" in name or name in paths:
        assert name in paths, f"Unknown exact path: {name}"
        return name
    matches = by_name[name]
    assert len(matches) == 1, f"Ambiguous/missing file: {name}: {matches}"
    return matches[0]


notes = load("coverage-notes.json")
confirmations = load("read-confirmations.json")
confirmed_paths = [resolve(k) for k in confirmations["confirmed"]]
assert len(confirmed_paths) == len(set(confirmed_paths)), "Duplicate read confirmation"
attested = {p: "Supported full-read assessment retained from the last reconciled 40-file checkpoint." for p in confirmed_paths}
for name, ranges in confirmations["recovered"].items():
    path = resolve(name)
    assert path not in attested, f"Duplicate recovered confirmation: {path}"
    total = len((ROOT / path).read_text().splitlines())
    cursor = 1
    for start, end in ranges:
        assert start == cursor and start <= end <= total, f"Noncontiguous/invalid read ranges: {path}"
        cursor = end + 1
    assert cursor == total + 1, f"Incomplete recovered ranges: {path}"
    attested[path] = "Complete non-truncated source ranges re-inspected: " + ", ".join(f"{a}–{b}" for a, b in ranges) + "."
reported = {resolve(k): v for k, v in notes["task_reported_full_read_unfinalized"].items()}
partial = {resolve(k): v for k, v in notes["partial_unfinalized"].items()}
prior = {resolve(k): v for k, v in notes["previous_scores_without_revised_assessments"].items()}
assessments = {}
for name in ["assessments.json", "assessments-continuation.json", "assessments-finalization.json"]:
    batch = load(name)
    for assessment in batch["assessments"]:
        path = resolve(assessment["file"], assessment.get("exactPath", False))
        assert path not in assessments, f"Duplicate assessment: {path}"
        points = assessment["points"]
        assert len(points) == len(WEIGHTS)
        for value, maximum in zip(points, WEIGHTS):
            assert value is None or (isinstance(value, (int, float)) and 0 <= value <= maximum)
        assert assessment["strengths"] and assessment["deductions"]
        denominator = sum(w for w, p in zip(WEIGHTS, points) if p is not None)
        score = round(100 * sum(p for p in points if p is not None) / denominator, 1)
        full = path in attested
        assessments[path] = dict(assessment, exactPath=path, sourceArtifact=name,
                                 fullReadConfirmed=full, normalizedScore=score,
                                 applicableMaximum=denominator)
        if "previous" in assessment:
            prior[path] = assessment["previous"]


def area(path):
    parts = Path(path).parts
    if "FastBrowserv4Tests" in parts:
        return "Unit tests"
    if "FastBrowserv4UITests" in parts:
        return "UI tests"
    if "Features" in parts:
        return parts[parts.index("Features") + 1]
    if "DesignSystem" in parts:
        return "DesignSystem"
    if "Core" in parts:
        return "Core"
    if path.endswith(".swift"):
        return "App root"
    return "Configuration/resources"


inventory = []
for path in paths:
    raw = (ROOT / path).read_bytes()
    if baseline:
        assert sha256(raw).hexdigest() == baseline[path], f"Source changed since review: {path}"
    binary = path.endswith(".png")
    item = {"path": path, "area": area(path), "bytes": len(raw),
            "sha256": sha256(raw).hexdigest(),
            "newlineCount": None if binary else raw.count(b"\n"),
            "logicalLines": None if binary else raw.count(b"\n") + int(bool(raw) and not raw.endswith(b"\n")),
            "previousScore": prior.get(path), "revisedScore": None}
    assessment = assessments.get(path)
    if path in EXCLUSIONS:
        item.update(status="excluded", reason=EXCLUSIONS[path])
    elif assessment and assessment["fullReadConfirmed"]:
        item.update(status="full-read-assessed", revisedScore=assessment["normalizedScore"],
                    assessmentArtifact=assessment["sourceArtifact"],
                    reason=attested.get(path, "Direct complete source read; deductions and surrounding evidence recorded in continuation batch."))
    elif assessment:
        item.update(status="saved-assessment-full-read-confirmation-pending", assessmentArtifact=assessment["sourceArtifact"],
                    reason="Substantive saved assessment retained; complete-read provenance may have been truncated. Revised grade withheld, not estimated.")
    elif path in reported:
        item.update(status="task-reported-full-read-unfinalized", reason=reported[path])
    elif path in partial:
        item.update(status="partial-unfinalized", reason=partial[path])
    else:
        item.update(status="pending", reason="No complete retained full-read assessment; no grade assigned. This does not assert that no earlier excerpts were inspected.")
    inventory.append(item)

counts = Counter(item["status"] for item in inventory)
swift = [item for item in inventory if item["path"].endswith(".swift")]
candidates = [item for item in inventory if item["status"] != "excluded"]
complete = all(item["status"] == "full-read-assessed" for item in candidates)
by_area = defaultdict(list)
for item in candidates:
    by_area[item["area"]].append(item)
areas = {}
for name, entries in sorted(by_area.items()):
    covered = [i for i in entries if i["status"] == "full-read-assessed"]
    areas[name] = {"candidates": len(entries), "fullyAssessed": len(covered),
                   "average": round(sum(i["revisedScore"] for i in covered) / len(covered), 1)
                   if len(covered) == len(entries) else None}
summary = {"status": "COMPLETE" if complete else "INCOMPLETE — not the requested completed re-audit",
           "inventoryEntries": len(inventory), "gradeCandidates": len(candidates),
           "swiftFilesIncludingGenerated": len(swift),
           "swiftNewlineCount": sum(i["newlineCount"] for i in swift),
           "swiftLogicalLines": sum(i["logicalLines"] for i in swift),
           "statusCounts": dict(sorted(counts.items())), "areas": areas,
           "overallGrade": round(sum(i["revisedScore"] for i in candidates) / len(candidates), 1) if complete else None,
           "overallFormula": "Equal-weight arithmetic mean of normalized per-file scores, only after every candidate is fully assessed. Not line-weighted; critical risks remain separate gates.",
           "scopeExclusions": ["Third-party dependencies and build outputs (none inventoried)",
                               ".rork managed state/history/skills (outside code-config scope; never edited by generator)",
                               "Audit artifacts/scripts themselves (review deliverables, not app code)"],
           "verification": notes["verification"]}
(OUT / "inventory.json").write_text(json.dumps({"summary": summary, "files": inventory}, indent=2) + "\n")

lines = ["# Static quality re-audit — incomplete coverage report", "", "> " + summary["status"], "",
         "This is a reproducible coverage/evidence checkpoint, not a completed whole-project grade. The earlier approximately 86/100 and earlier area averages remain provisional and are not validated by this report.", "",
         "## Scope and reconciled coverage", "",
         f"- {len(inventory)} inventory entries; {len(candidates)} grade candidates; {counts['excluded']} explicit exclusions.",
         f"- {len(swift)} Swift files including generated configuration; {summary['swiftNewlineCount']:,} newline characters and {summary['swiftLogicalLines']:,} logical lines.",
         "- Correction to earlier inventory claim: exact enumeration finds 134 Swift files, not 135; consequently the inventory is 145 entries and 142 candidates, not the tentative 146/143. No file was removed to change those totals."]
for status, count in sorted(counts.items()):
    lines.append(f"- {status}: {count}.")
for item in swift:
    if item["logicalLines"] != item["newlineCount"]:
        lines.append(f"- Count reconciliation: `{item['path']}` lacks a terminal newline; {item['newlineCount']} newline characters, {item['logicalLines']} logical lines.")
lines += ["", "Saved assessments are preserved as drafts wherever read output was truncated. Only the explicit read-confirmations.json allowlist and fully reconciled recovered ranges can authorize a published score; legacy batch flags and coverage-note claims cannot. A range ledger records reviewer attestations, not automated proof of comprehension. Unconfirmed scores remain withheld; confirmed subsets are not a whole-project sample.", "",
          "## Method and confidence", "",
          "- C correctness 30; S safety/privacy/failure handling 20; M maintainability 15; R resources/responsiveness 15; P platform fit/clarity 10; V meaningful verification 10.",
          "- Score = 100 × earned applicable points ÷ applicable maximum. N/A categories are omitted, not awarded free points; denominator is printed for every graded entry.",
          "- Prior values are the available provisional grades. Unknown previous scores remain unknown; no delta is fabricated from an area average.",
          "- Numeric points are reviewer judgments tied to stated responsibilities and deductions, not measured defect probabilities. Static risks are distinguished from demonstrated code paths; all runtime outcomes remain untested.",
          "- No credit for comments, short files, lack of warning markers or launch-only tests. Test-source review measures assertion meaning; it is not a passing result.",
          "- The audit generator checks file resolution, duplicates, score bounds, hashes and arithmetic only. It does not build, run or test the app.", "",
          "## Priority findings", "", "See [findings.md](findings.md) for the numbered findings, evidence chains, confidence, counterexamples and limits. A score average must not dilute high-priority authentication, secret handling, origin binding or persistence failures.", "",
          "## Area averages and overall grade", "",
          "An area average is withheld unless every candidate in that area has a confirmed complete assessment. No subset average is substituted.", ""]
for name, data in areas.items():
    value = "WITHHELD" if data["average"] is None else f"{data['average']:.1f}/100"
    lines.append(f"- **{name}: {value}** — {data['fullyAssessed']}/{data['candidates']} fully assessed.")
lines += ["", "**Overall grade: WITHHELD.** " + summary["overallFormula"], "",
          "## Explicit exclusions", ""]
for path, reason in EXCLUSIONS.items():
    lines.append(f"- `{path}` — {reason}")
for exclusion in summary["scopeExclusions"]:
    lines.append("- " + exclusion)
lines += ["", "## One entry per grade candidate", ""]
for item in candidates:
    path = item["path"]
    old = item["previousScore"]
    lines += [f"### `{path}`", "", f"- Coverage: **{item['status']}**; {item['logicalLines']} logical lines.",
              f"- Previous score: {str(old) + '/100 (provisional)' if old is not None else 'unavailable; not inferred' }."]
    if item["status"] != "full-read-assessed":
        lines += ["- Revised score: **WITHHELD**. " + item["reason"]]
        if path in assessments:
            a = assessments[path]
            lines += [f"- Retained evidence source: `{a['sourceArtifact']}`; strengths and deductions require final whole-file confirmation, not an estimated grade.",
                      "- Observed strengths: " + a["strengths"], "- Recorded deductions/risks (unfinalized): " + a["deductions"]]
        else:
            lines += ["- Strengths/deductions: not finalized; inventing them would misrepresent coverage."]
    else:
        a = assessments[path]
        score = item["revisedScore"]
        delta = f"; change {score - old:+.1f}" if old is not None else ""
        parts = ", ".join(f"{k} {'N/A' if p is None else str(p) + '/' + str(w)}" for k, p, w in zip(LABELS, a["points"], WEIGHTS))
        lines += [f"- Revised static score: **{score:.1f}/100**{delta}. Applicable maximum: {a['applicableMaximum']}; {parts}.",
                  "- Strengths: " + a["strengths"], "- Deductions and revision basis: " + a["deductions"]]
    lines += [""]
lines += ["## What remains before the approved audit is complete", "",
          "- Recover/confirm complete reads for the original unconfirmed assessments; finalize task-reported reads and all pending sources/tests.",
          "- Complete cross-file journeys in the remaining browser/core/multi-window/card/automation code and associated test assertions.",
          "- Finish privacy/API usage classification and configuration evidence before any compliance conclusion.",
          "- Recompute all area/overall grades only when coverage is complete; keep major risk gates visible independently of arithmetic.",
          "- No app edits, builds, tests or releases are authorized by this static-only scope. Runtime, performance and failure-injection validation remain explicitly unperformed.", ""]
(OUT / "report.md").write_text("\n".join(lines))
print(json.dumps(summary, indent=2))
