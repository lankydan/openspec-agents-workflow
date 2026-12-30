# Stage 6: Raise PR & Address Review Comments

**Goal:** Open a clean, traceable pull request using the OpenSpec and verification artifacts, address PR review feedback with verified fixes, and archive the OpenSpec change after merge.

## Inputs

- `change-id`
- `openspec/changes/<change-id>/{proposal.md,specs/,design.md,tasks.md}`
- `workflow/runs/<change-id>/reviews/code-{spec,pm,swe,qa}.md`
- `workflow/runs/<change-id>/divergences.md` (if any)
- Passing test evidence from Stage 4

## Preconditions

- All Stage 5 reviews (`spec`, `pm`, `swe`, `qa`) are **`APPROVE`** or **`COMMENT`** (no unresolved `CRITICAL`/`HIGH` findings), **or** the human explicitly approved overriding an escalated item.
- If `workflow/runs/<change-id>/decisions.md` exists, the **single batched Stage 5→6 review** is complete: all active entries (from Stage 3, Stage 5, and any Delta Re-Plan) are **approved by the user** with no `pending`/`questioned` disagreements remaining, and all **active/kept/agreed notable/significant** entries have been synced into `openspec/changes/<change-id>/`.
- Working tree is clean/ready and tests pass.
- `gh` CLI is installed and authenticated (`gh auth status`). If unavailable, generate the complete PR title + body text for the user to paste manually and stop cleanly.

## Steps

### A. Raise the Pull Request
1. Create/confirm a feature branch and push commits to the remote (never push directly to `main`/`master`).
   - *Safety check:* Confirm with the human before force-pushing or modifying shared branches.
2. Build the PR description from verified artifacts:
   - **Summary / Why:** distilled from `proposal.md`.
   - **Key Changes & Design Decisions:** distilled from `design.md` (including YAGNI trade-offs & security/perf notes).
   - **Plan Divergences:** copied from `divergences.md` (or "None").
   - **Verification Evidence:** exact test/lint/build commands + pass counts from Stage 4.
   - **Manual Testing:** concrete results + cleanup confirmation if opted in (`not requested in plan` or `skipped — <reason>` otherwise; note explicitly if any user-approved non-local write occurred).
   - **Multi-Persona Review Summary:** verdict table for `spec`, `pm`, `swe`, `qa` + any accepted `MEDIUM`/`LOW` follow-ups.
   - **Checklist:** note whether `openspec validate <change-id> --strict` passed.
3. Run `gh pr create --title "<concise title>" --body-file <tmp-body>` (clean up any temp body file afterward).

### B. Address Review Comments Loop
1. Fetch PR review state, comments, and CI status:
   - `gh pr view <num> --json state,reviewDecision,statusCheckRollup,reviews,comments`
   - Fetch inline review threads (via `gh api` or `gh pr diff`).
2. For each unresolved comment:
   - **Clear fix / valid bug / test gap:** apply minimal fix, re-run affected tests (and full suite if non-trivial), commit & push, reply briefly referencing the commit/evidence.
   - **Disagreement / product ambiguity / scope expansion:** do **not** silently concede or expand scope—draft a factual response and ask the human before replying if the decision is material.
   - **CI failure:** inspect failing logs (`gh pr checks` / `gh run view --log-failed`), fix root cause, re-verify locally, push.
3. Repeat until CI is green and review threads are resolved / approved.

### C. Post-Merge Archive
Only **after** the PR is approved and merged:
1. Run `/opsx:archive` (or `openspec archive <change-id>`) so delta specs merge into `openspec/specs/` and the change record is archived.
2. Verify `openspec validate --all --strict` passes if `openspec` CLI is available.
