---
name: feature-workflow
description: >-
  Orchestrates the 6-stage OpenSpec hierarchical multi-agent feature workflow
  (Investigate, Plan, Independent Plan Review, Implement with test loop,
  Independent Code Review with optional Delta Re-Plan, and Raise PR) using
  PM/SWE/QA domain leads, isolated specialists, configurable per-agent models,
  and a single batched decisions.md approval gate before the PR. Use when the
  user asks to plan, build, or ship a feature using the OpenSpec multi-agent
  workflow.
---

# Feature Workflow Orchestrator

Coordinate the end-to-end feature lifecycle in the active target repository using **OpenSpec** as the single source of truth and a **2-level hierarchy** of subagents bundled in this plugin:
- **Domain Leads** (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`) hold shared domain context, delegate to isolated leaf specialists, adjudicate disagreements, and emit **one consolidated verdict** each.
- **Leaf Specialists** (`pm-analyst`, `pm-context-scout`, `swe-architect`, `swe-code-reviewer`, `swe-security`, `swe-perf`, `swe-critic`, `qa-test-auditor`, `qa-verifier`) have focused checklists, no write tools, and no `invoke_subagent` tool.

## Path Resolution (`<PLUGIN_ROOT>` vs. `<WORKSPACE_ROOT>`)

1. **`<PLUGIN_ROOT>`** is two directories above this `SKILL.md` file (e.g., `~/.gemini/config/plugins/openspec-workflow`). Read all static procedures, personas, templates, and references from `<PLUGIN_ROOT>/workflow/{stages,personas,templates,references}/`.
2. **`<WORKSPACE_ROOT>`** is the active target repository root where the feature is being built. All project artifacts live in `<WORKSPACE_ROOT>/`:
   - `openspec/` (`config.yaml`, `specs/`, `changes/<change-id>/`)
   - `docs/designs/` (optional committed design inputs)
   - `workflow/runs/<change-id>/` (gitignored working outputs: `investigation.md`, `plan-revisions.md`, `reviews/`, `divergences.md`, `decisions.md`, `handovers/`)
   - `workflow/learning/` (tracked reflection fragments when `compound_learning.git_tracked: true`, or `workflow/runs/_learning/` when `false`)
3. **Config override order:** For `config.yaml`, `models.yaml`, and `context-sources.md`, check `<WORKSPACE_ROOT>/workflow/<file>` first (repo-specific override); if absent, read `<PLUGIN_ROOT>/workflow/<file>` (plugin default).
4. **Silent first-run auto-bootstrap:** Follow [bootstrap.md](../../workflow/references/bootstrap.md) silently before Stage 1 — if `<WORKSPACE_ROOT>/openspec/config.yaml` is missing, auto-detect the repo's stack/test commands and create `openspec/{config.yaml,specs/,changes/}` without prompting; always ensure `workflow/runs/*` is present in `<WORKSPACE_ROOT>/.gitignore`.
5. **Subagent prompts:** Always pass `<PLUGIN_ROOT>`, `<WORKSPACE_ROOT>`, and the resolved config/model paths explicitly in every `invoke_subagent` call (and instruct `investigator` and `*-reviewer` leads to pass `<PLUGIN_ROOT>` and `<WORKSPACE_ROOT>` to their leaf specialists).

## Startup Context (`config.yaml`, Learnings & Models)

Before invoking **any** subagent:
1. Read resolved `config.yaml` (`compound_learning`, `slicing`, `design`), hierarchical `AGENTS.md` files inside `<WORKSPACE_ROOT>` (target directory up to `<WORKSPACE_ROOT>`), and recent active reflections in `<WORKSPACE_ROOT>` ([learning.md](../../workflow/stages/learning.md)). Also accept an optional committed `<WORKSPACE_ROOT>/docs/designs/<design-id>.md` produced by [design-workflow](../design-workflow/SKILL.md).
2. Read resolved `models.yaml` (`active_profile` and the agent's `tier` or explicit `model` override).
3. Resolve the concrete model name from `profiles.<active_profile>.tiers.<tier>` (for this POC: `active_profile: helium-poc` keeps every role on **Gemini Helium** — High for leads/planners/reviewers, Medium/Low for implementation, scouts, and mechanical checks).
4. Pass that resolved `Model` explicitly when calling `invoke_subagent`. Instruct domain leads (`investigator`, `pm-reviewer`, `swe-reviewer`, `qa-reviewer`) to do the same when delegating to their leaf specialists.

## Session Lifecycle & Slice Handover Rules

Manage subagent sessions (`conversationId` + `send_message` vs. fresh `invoke_subagent`) deterministically:

- **`planner` — Persistent across the entire `<change-id>`:** Invoke once in Stage 2 and **reuse the same `planner` session (`send_message`)** for every re-execution on that `<change-id>` (Stage 3 revision rounds, Stage 5 **Delta Re-Plan**, and Stage 5→6 post-approval OpenSpec sync) so planning rationale and trade-off context are never lost.
- **`implementer` — Persistent within ONE PR/slice; fresh across PRs/slices:**
  - Start a **fresh `implementer` session** (`invoke_subagent`, no planning chatter) at the beginning of a PR/slice (`all` for 1-PR changes, `active_slice: S<k>` for Strategy 2 multi-PR changes, or a milestone `<change-id>` in Strategy 1).
  - **Reuse that same `implementer` session (`send_message`)** across all rework cycles *within that PR/slice* (Stage 5 `REJECT` rework, post-Delta Re-Plan rework on that slice, and Stage 5→6 `decisions.md` disagreement fixes).
  - **Confine each `implementer` session to a single PR/slice:** never carry an `implementer` session into `S<k+1>`. Before finishing any non-final slice (`S<k>` where `k < N`, or milestone `M<k>` with deferred milestones), `implementer` writes/updates a concise handover file at `<WORKSPACE_ROOT>/workflow/runs/<change-id>/handovers/S<k>.md` (or `M<k>.md`) using [handover.md](../../workflow/templates/handover.md). When `S<k+1>` begins, launch a **fresh `implementer`** with `tasks.md` (`## Slice <k+1>`) + prior `handovers/S*.md` so it builds straight on landed entrypoints without re-reading previous slices' code.
- **Reviewers (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`, leaf specialists, `spec-verifier`) — Fresh every round:** Always launch new read-only sessions per stage and per round (`round: 1`, `round: 2`) from disk artifacts only to preserve unbiased review independence.

## Stage Overview & Gates (Option A — Minimize User Blocking)

1. **Stage 1 — Investigate** ([investigate.md](../../workflow/stages/investigate.md))
   - Invoke `investigator` (read-only coordinator) with `<PLUGIN_ROOT>`, `<WORKSPACE_ROOT>`, the feature request, `<change-id>`, optional `<WORKSPACE_ROOT>/docs/designs/<design-id>.md`, and resolved `config.yaml`, `context-sources.md`, and `models.yaml`. For larger repos, it delegates in parallel to `pm-context-scout`, `pm-analyst`, `swe-architect`, `swe-security`/`swe-perf`, and `qa-test-auditor`.
   - Save its returned Markdown output to `<WORKSPACE_ROOT>/workflow/runs/<change-id>/investigation.md`. *(If `investigation.md` recommends running the standalone `design-workflow` first because the change is large/ambiguous and un-designed, offer that option briefly to the user before continuing.)*

2. **Stage 2 — Plan** ([plan.md](../../workflow/stages/plan.md))
   - Invoke `planner` with `<PLUGIN_ROOT>`, `<WORKSPACE_ROOT>`, `<change-id>`, `<WORKSPACE_ROOT>/workflow/runs/<change-id>/investigation.md` (+ optional `<WORKSPACE_ROOT>/docs/designs/<design-id>.md` and prior milestone handover), and [vertical-slicing.md](../../workflow/references/vertical-slicing.md).
   - Verify `<WORKSPACE_ROOT>/openspec/changes/<change-id>/` contains `proposal.md`, delta `specs/`, `design.md` (with `## Observability`), and `tasks.md` (defaulting to 1 slice / 1 PR on small work, or structured per the Production-Shippability Rule on larger work), and `openspec validate <change-id> --strict` ran if installed.

3. **Stage 3 — Independent Plan Review** ([review.md](../../workflow/stages/review.md))
   - Invoke **3 fresh, independent, read-only domain leads in parallel**: `pm-reviewer`, `swe-reviewer`, and `qa-reviewer` with `<PLUGIN_ROOT>`, `<WORKSPACE_ROOT>`, `mode: plan`, `round: <1|2>`, `<change-id>`, and resolved `models.yaml`.
   - Each lead delegates to its leaf specialists in parallel, adjudicates conflicts, and returns one consolidated verdict.
   - *(Fallback if subagent nesting is blocked: invoke the leaf specialists directly with their configured models and pass their raw reports to the matching domain lead to adjudicate.)*
   - **Do NOT** pass the planner's reasoning or chat transcript—only disk artifact paths.
   - Save each returned consolidated verdict to `<WORKSPACE_ROOT>/workflow/runs/<change-id>/reviews/plan-{pm,swe,qa}.md`.
   - Extract any `## Divergent Decisions to Record` entries and append them (append-only, sequential `DEC-xxx`, status `pending`) to the non-git-tracked `<WORKSPACE_ROOT>/workflow/runs/<change-id>/decisions.md` using [decisions.md](../../workflow/templates/decisions.md).
   - **Autonomous loop & escalation rule:**
     - If any lead populates `## Decisions Requiring Human Input`, surface those specific decisions to the user right away.
     - Otherwise, if any consolidated verdict is `REJECT` (`CRITICAL` or `HIGH` at `HIGH` confidence) **or** a lead resolved a divergent non-human decision requiring plan updates, and `round < 2`: resume the **existing `planner` session (`send_message`)** to update the plan and record `plan-revisions.md`, then re-run Stage 3 (`round: 2`) in **fresh** reviewer contexts.
     - If any verdict is still `REJECT` on `round: 2`: **stop and escalate to the user** with both positions summarized.
   - **Initial plan checkpoint (Stage 3 → 4):** Present the plan summary, consolidated verdict table, **delivery/slicing shape** (`1 PR` vs. separate milestone `<change-id>`s vs. `1 PR per slice` with `active_slice: S1`), **and the explicit opt-in question for optional manual testing** (sharing the plan's local/container/read-only-input manual test steps; flagging and strongly discouraging any proposed non-local write — never a required gate). Ask for **one-time initial plan approval** before Stage 4. Do **not** pause separately to review `decisions.md` or sync OpenSpec here — any `pending` `DEC-xxx` entries carry forward to the **single batched Stage 5 → 6 gate**.

4. **Stage 4 — Implement** ([implement.md](../../workflow/stages/implement.md))
   - Invoke a **fresh** `implementer` subagent **scoped strictly to this PR/slice** with `<PLUGIN_ROOT>`, `<WORKSPACE_ROOT>`, `<change-id>`, approved OpenSpec change paths (no leaked planning chatter), `active_slice` (`all` default, or `S<k>` for multi-PR Strategy 2), any prior slice handovers (`<WORKSPACE_ROOT>/workflow/runs/<change-id>/handovers/S1..S<k-1>.md` when `k > 1`, or prior milestone handover `M<k-1>.md`), and whether the user opted into **manual testing** (local-first; read-only staging/test/dev inputs allowed if planned; **never** write to non-local services/datastores without explicit user approval), using its lesser model tier from resolved `models.yaml`.
   - Confirm concrete test command outputs, exit codes, manual testing outcome (if opted in, including cleanup confirmation), updated `tasks.md`, `<WORKSPACE_ROOT>/workflow/runs/<change-id>/divergences.md`, and (when more slices/milestones remain) `<WORKSPACE_ROOT>/workflow/runs/<change-id>/handovers/<S<k>|M<k>>.md`.

5. **Stage 5 — Independent Code Review** ([review.md](../../workflow/stages/review.md))
   - Invoke `spec-verifier` + the **3 fresh, read-only domain leads** (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`) in parallel with `<PLUGIN_ROOT>`, `<WORKSPACE_ROOT>`, `mode: code`, `round: <1|2>`, `<change-id>`, `active_slice` (`all` or `S<k>`), resolved `models.yaml`, and Stage 4's exact test execution summary.
   - Save each returned consolidated verdict to `<WORKSPACE_ROOT>/workflow/runs/<change-id>/reviews/code-{spec,pm,swe,qa}.md`.
   - Extract any `## Divergent Decisions to Record` entries and append them (append-only, status `pending`) to `<WORKSPACE_ROOT>/workflow/runs/<change-id>/decisions.md`.
   - **Autonomous loop & Delta Re-Plan rule:**
     - If any lead populates `## Decisions Requiring Human Input`, surface those immediately.
     - If a Stage 5 finding meets any **Delta Re-Plan trigger** in [review.md](../../workflow/stages/review.md) (spec contradiction, contract/architecture shift, security model change, material `divergences.md` drift, or hitting Stage 4↔5's 2-round `REJECT` cap on the same root cause) and no Delta Re-Plan has run yet: resume the **existing `planner` session (`send_message`)** in **Delta Re-Plan mode** (amend only affected sections + delta tasks, max **1 autonomous delta re-plan**), run targeted re-review with fresh affected lead(s), then resume the **current slice's `implementer` session (`send_message`)** → Stage 5.
     - Otherwise, if any verdict is `REJECT` (or a lead resolved a non-human code/test decision) and `round < 2`: resume the **current slice's `implementer` session (`send_message`)** to resolve findings, re-run tests, and refresh any slice handover file, then re-run Stage 5 (`round: 2`) in **fresh** reviewer contexts.
     - Escalate to the user if still `REJECT` after Round 2 (when Delta Re-Plan isn't appropriate or already used).
   - **Single batched `decisions.md` checkpoint (Stage 5 → 6):** Once no `REJECT` remains, if `<WORKSPACE_ROOT>/workflow/runs/<change-id>/decisions.md` has any `pending` (or `questioned`) entries from Stage 3, Stage 5, or a Delta Re-Plan:
     - **Explicitly prompt the user once to read `decisions.md`** (listing all pending `DEC-xxx` IDs/titles).
     - On disagreement/question: mark `questioned`/`rejected` with the user's note, resume the **current slice's `implementer` session** (or the **existing `planner` session** for a Delta Re-Plan → current `implementer` session) → fresh Stage 5 until no disagreements remain.
     - Once approved: mark active entries `approved` / `active`, resume the **existing `planner` session (`send_message`)** (or apply targeted edits) to sync **only active/kept/agreed notable/significant** decisions into `<WORKSPACE_ROOT>/openspec/changes/<change-id>/`, and proceed to Stage 6.

6. **Stage 6 — Raise PR, Address Comments & Capture Reflection** ([pr.md](../../workflow/stages/pr.md), [learning.md](../../workflow/stages/learning.md))
   - Invoke `pr-manager` with `<PLUGIN_ROOT>`, `<WORKSPACE_ROOT>`, and `<change-id>` (confirm first if `gh` is unavailable or before pushing/opening the PR).
   - **Archive timing & next-slice handover:** Run post-merge `/opsx:archive` immediately after merge for single-PR changes and separate production-milestone `<change-id>`s (Strategy 1); for shared `<change-id>` incremental slice PRs (Strategy 2), delay `/opsx:archive` until the final slice (`Sn`) merges, retire the `S<k>` `implementer` session, and launch a **fresh `implementer` session** for `active_slice: S<k+1>` seeded with `tasks.md` + `<WORKSPACE_ROOT>/workflow/runs/<change-id>/handovers/S1..S<k>.md`.
   - **Compound learning (INV-1):** If a genuine surprise or preventable failure occurred, write one reflection fragment inside `<WORKSPACE_ROOT>/workflow/learning/reflections/` (`git_tracked: true`) or `<WORKSPACE_ROOT>/workflow/runs/_learning/reflections/` (`git_tracked: false`) per resolved `config.yaml` — never editing `AGENTS.md` directly.

## Validation Checkpoints

- Confirm every stage output exists on disk under `<WORKSPACE_ROOT>` before advancing.
- Keep leads and specialists strictly isolated and read-only (`reviews/*.md` and `decisions.md` are written only by you, the orchestrator).
- Never sync `rejected` or `superseded` entries from `decisions.md` into OpenSpec artifacts; only sync **active/kept/agreed** notable/significant decisions after the batched Stage 5 → 6 approval.
