# Review Verdict: `<pm | swe | qa | spec>` (`<plan | code>`)

- **Change ID:** `<change-id>`
- **Mode:** `<plan | code>`
- **Round:** `<1 | 2>`
- **Review Mode Used:** `<THOROUGH | ADVERSARIAL — reason>`
- **Verdict:** `<APPROVE | COMMENT | REJECT>` *(based on **adjudicated** findings at `HIGH` confidence: any `CRITICAL`/`HIGH` at `HIGH` confidence → `REJECT`; only `MEDIUM`/`LOW` → `COMMENT`; clean → `APPROVE`. Low-confidence `CRITICAL`/`HIGH` findings go to `## Open Questions` and do **not** block on their own.)*
- **Human Input Required:** `<no | yes — see Decisions Requiring Human Input>`

## Summary

<2–4 sentences: overall readiness, highest-signal findings, and any key trade-off resolved by the domain lead. Never end with a content-free sign-off.>

- **By Severity (HIGH/MEDIUM confidence):** CRITICAL: `<N>` | HIGH: `<N>` | MEDIUM: `<N>` | LOW: `<N>`
- **Open Questions (low-confidence, non-blocking):** `<N>`

## Evidence Reviewed

- Files / specs / diffs inspected: `<exact file:line ranges, git diff scope, or PR/issue refs>`
- Commands run: `<exact read-only commands + exit status + result summary, or "None">`
- Context gaps (if any): `<e.g., gh unavailable, missing test log, skipped specialist with written justification>`

## Specialist Reports & Adjudication *(domain leads only)*

| Specialist | Raw Verdict | Top Finding(s) | Lead Disposition (`Accepted` / `Adjusted` / `Dismissed` / `N/A`) | Rationale |
| :--- | :---: | :--- | :---: | :--- |
| `<specialist-name>` | `<APPROVE/COMMENT/REJECT/N/A>` | `<ID or summary>` | `<disposition>` | `<why kept, recalibrated, or resolved against another specialist>` |

### Conflicts Resolved by Lead
- <e.g., "`swe-architect` proposed a strategy interface; `swe-critic` flagged single caller. Resolved in favor of inline helper per YAGNI rule." — or "None.">

## Adjudicated Findings

### CRITICAL *(must fix — triggers `REJECT` when Confidence is `HIGH`)*
- **`[<PERSONA>-C1]`** *(from `<specialist>`)* — `<file:line or backtick-quoted plan excerpt>`
  - **Confidence:** `<HIGH | MEDIUM>`
  - **Issue / Root Cause:** <concrete defect with evidence — why it fails>
  - **Impact / Blast Radius:** <realistic worst case and who/what is affected>
  - **Recommended fix:** <concrete, implementable change or deletion>

### HIGH *(must fix — triggers `REJECT` when Confidence is `HIGH`)*
- **`[<PERSONA>-H1]`** *(from `<specialist>`)* — `<file:line or backtick-quoted plan excerpt>`
  - **Confidence:** `<HIGH | MEDIUM>`
  - **Issue / Root Cause:** <concrete problem with evidence>
  - **Impact:** <realistic consequence>
  - **Recommended fix:** <concrete, implementable change or deletion>

### MEDIUM *(non-blocking — triggers `COMMENT` if no blocking CRITICAL/HIGH)*
- **`[<PERSONA>-M1]`** *(from `<specialist>`)* — `<file:line or section>`
  - **Confidence:** `<HIGH | MEDIUM>`
  - **Issue:** <concrete issue>
  - **Suggestion:** <actionable improvement or concrete test deletion>

### LOW *(optional nit)*
- **`[<PERSONA>-L1]`** *(from `<specialist>`)* — `<file:line or section>`
  - **Note:** <brief note>

## Open Questions *(low-confidence `CRITICAL`/`HIGH` or refutable findings — surfaced, non-blocking)*
- **`[<PERSONA>-Q1]`** *(original severity: `<CRITICAL|HIGH>`, Confidence: `LOW`)* — `<location>`
  - **Question / Hypothesis:** <why it might be a problem and what evidence would confirm/refute it>
  - **Action if confirmed:** <concrete fix>

## Positive Observations
- <1–3 specific strengths worth reinforcing (omit only if nothing notable)>

## Checklist Verification

| Criterion | Status (`PASS` / `FAIL` / `N/A`) | Notes / Evidence |
| :--- | :---: | :--- |
| `<criterion from persona file or OpenSpec verify>` | `<status>` | `<file:line / command evidence>` |

## Divergent Decisions to Record *(domain leads only — leave as `"None"` unless all 4 criteria hold)*

Record an entry here **only** when **all four** conditions are true:
1. Leaf specialist(s) could **not** decisively resolve the point.
2. It was elevated to you (`pm-reviewer`, `swe-reviewer`, or `qa-reviewer`).
3. You **resolved it** using information available at the lead level.
4. The resolution **diverges from the original plan** (`openspec/changes/<change-id>/`).

*(The orchestrator appends these to the non-git-tracked `workflow/runs/<change-id>/decisions.md` using `workflow/templates/decisions.md`.)*

- **`DEC-pending` — `<short title>`** *(or `"None — all resolved points align with the original plan."`)*
  - **Specialist(s) Involved:** `<names>`
  - **Why Leaf Specialists Couldn't Resolve:** <conflict, ambiguity, or missing cross-domain context>
  - **Original Plan:** <what `proposal.md` / `specs/` / `design.md` / `tasks.md` originally specified>
  - **Lead Decision (Divergence):** <what changed and why>
  - **Evidence Used at Lead Level:** <exact file paths, specs, PRs, diff lines, or test outputs>
  - **Notable / Significant for OpenSpec?** `<yes — target artifact(s): proposal|specs|design|tasks | no — minor detail>`

## Decisions Requiring Human Input *(ONLY when lead cannot decide decisively)*
- **<decision topic>** *(or "None — all findings resolved decisively by lead.")*
  - **Options:** `<Option A vs. Option B>`
  - **Specialists involved & why human call is needed:** `<trade-off / risk tolerance / product priority>`
  - **Lead recommendation:** `<preferred option + reason>`

## Escalation Notes *(only if Round 2 still returns `REJECT`)*
- <clear statement of unresolved disagreement and options for the human>

## Final Response Contract
- Your **LAST** message must contain this complete structured deliverable (never rely on earlier commentary).
- Never end with a content-free sign-off (`"done"`, `"looks good"`, `"no further comments"`).
