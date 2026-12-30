# Review Verdict: `<pm | swe | qa | spec>` (`<plan | code>`)

- **Change ID:** `<change-id>`
- **Mode:** `<plan | code>`
- **Round:** `<1 | 2>`
- **Verdict:** `<APPROVE | COMMENT | REJECT>` *(based on **adjudicated** findings: any `CRITICAL` or `HIGH` → `REJECT`; only `MEDIUM`/`LOW` → `COMMENT`; clean → `APPROVE`)*
- **Human Input Required:** `<no | yes — see Decisions Requiring Human Input>`

## Summary

<2–4 sentences summarizing overall readiness, the highest-signal findings, and any key trade-off resolved by the domain lead.>

## Evidence Reviewed

- Files / specs / diffs inspected: `<exact paths, git diff scope, or PR/issue refs>`
- Commands run: `<exact read-only commands + result summary, or "None">`
- Context gaps (if any): `<e.g., gh unavailable, missing test log, skipped specialist with justification>`

## Specialist Reports & Adjudication *(domain leads only)*

| Specialist | Raw Verdict | Top Finding(s) | Lead Disposition (`Accepted` / `Adjusted` / `Dismissed` / `N/A`) | Rationale |
| :--- | :---: | :--- | :---: | :--- |
| `<specialist-name>` | `<APPROVE/COMMENT/REJECT/N/A>` | `<ID or summary>` | `<disposition>` | `<why kept, downgraded, or resolved against another specialist>` |

### Conflicts Resolved by Lead
- <e.g., "`swe-architect` proposed a strategy interface; `swe-critic` flagged single caller. Resolved in favor of inline helper per YAGNI rule." — or "None.">

## Adjudicated Findings

### CRITICAL *(must fix — triggers `REJECT`)*
- **`[<PERSONA>-C1]`** *(from `<specialist>`)* — `<location>`
  - **Issue:** <concrete problem with evidence>
  - **Recommended fix:** <minimal, actionable change or deletion>

### HIGH *(must fix — triggers `REJECT`)*
- **`[<PERSONA>-H1]`** *(from `<specialist>`)* — `<location>`
  - **Issue:** <concrete problem with evidence>
  - **Recommended fix:** <minimal, actionable change or deletion>

### MEDIUM *(non-blocking — triggers `COMMENT` if no CRITICAL/HIGH)*
- **`[<PERSONA>-M1]`** *(from `<specialist>`)* — `<location>`
  - **Issue:** <concrete issue>
  - **Suggestion:** <actionable improvement or test deletion>

### LOW *(optional nit)*
- **`[<PERSONA>-L1]`** *(from `<specialist>`)* — `<location>`
  - **Note:** <brief note>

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
