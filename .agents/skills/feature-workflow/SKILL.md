---
name: feature-workflow
description: >-
  Orchestrates the 6-stage OpenSpec hierarchical multi-agent feature workflow
  (Investigate, Plan, Independent Plan Review, Implement with test loop,
  Independent Code Review with optional Delta Re-Plan, and Raise PR) using
  PM/SWE/QA domain leads, isolated specialists, configurable per-agent models
  (workflow/models.yaml), and a single batched decisions.md approval gate before
  the PR. Use when the user asks to plan, build, or ship a feature using the
  OpenSpec multi-agent workflow.
---

# Feature Workflow Orchestrator

Coordinate the end-to-end feature lifecycle using **OpenSpec** as the single source of truth and a **2-level hierarchy** of agents from `.agents/agents/`:
- **Domain Leads** (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`) hold shared domain context, delegate to isolated leaf specialists, adjudicate disagreements, and emit **one consolidated verdict** each.
- **Leaf Specialists** (`pm-analyst`, `pm-context-scout`, `swe-architect`, `swe-code-reviewer`, `swe-security`, `swe-perf`, `swe-critic`, `qa-test-auditor`, `qa-verifier`) have focused checklists, no write tools, and no `invoke_subagent` tool.

## Model Selection (`workflow/models.yaml`)

Before invoking **any** subagent:
1. Read `workflow/models.yaml` (`active_profile` and the agent's `tier` or explicit `model` override).
2. Resolve the concrete model name from `profiles.<active_profile>.tiers.<tier>` (for this POC: `active_profile: helium-poc` keeps every role on **Gemini Helium** — High for leads/planners/reviewers, Medium/Low for implementation, scouts, and mechanical checks).
3. Pass that resolved `Model` explicitly when calling `invoke_subagent`. Instruct domain leads (`investigator`, `pm-reviewer`, `swe-reviewer`, `qa-reviewer`) to do the same when delegating to their leaf specialists.

## Stage Overview & Gates (Option A — Minimize User Blocking)

1. **Stage 1 — Investigate** ([investigate.md](../../../workflow/stages/investigate.md))
   - Invoke `investigator` (read-only coordinator) with the feature request, `<change-id>`, `workflow/context-sources.md`, `workflow/models.yaml`, and `workflow/personas/`. For larger repos, it delegates in parallel to `pm-context-scout`, `pm-analyst`, `swe-architect`, `swe-security`/`swe-perf`, and `qa-test-auditor`.
   - Save its returned Markdown output to `workflow/runs/<change-id>/investigation.md`.

2. **Stage 2 — Plan** ([plan.md](../../../workflow/stages/plan.md))
   - Invoke `planner` with `<change-id>` and `workflow/runs/<change-id>/investigation.md`.
   - Verify `openspec/changes/<change-id>/` contains `proposal.md`, delta `specs/`, `design.md`, and `tasks.md` (and `openspec validate <change-id> --strict` ran if installed).

3. **Stage 3 — Independent Plan Review** ([review.md](../../../workflow/stages/review.md))
   - Invoke **3 fresh, independent, read-only domain leads in parallel**: `pm-reviewer`, `swe-reviewer`, and `qa-reviewer` with `mode: plan`, `round: <1|2>`, `<change-id>`, and `workflow/models.yaml`.
   - Each lead delegates to its leaf specialists in parallel, adjudicates conflicts, and returns one consolidated verdict.
   - *(Fallback if subagent nesting is blocked: invoke the leaf specialists directly with their configured models and pass their raw reports to the matching domain lead to adjudicate.)*
   - **Do NOT** pass the planner's reasoning or chat transcript—only disk artifact paths.
   - Save each returned consolidated verdict to `workflow/runs/<change-id>/reviews/plan-{pm,swe,qa}.md`.
   - Extract any `## Divergent Decisions to Record` entries and append them (append-only, sequential `DEC-xxx`, status `pending`) to the non-git-tracked `workflow/runs/<change-id>/decisions.md` using [decisions.md](../../../workflow/templates/decisions.md).
   - **Autonomous loop & escalation rule:**
     - If any lead populates `## Decisions Requiring Human Input`, surface those specific decisions to the user right away.
     - Otherwise, if any consolidated verdict is `REJECT` (`CRITICAL` or `HIGH`) **or** a lead resolved a divergent non-human decision requiring plan updates, and `round < 2`: invoke `planner` to update the plan and record `plan-revisions.md`, then re-run Stage 3 (`round: 2`) in **fresh** contexts.
     - If any verdict is still `REJECT` on `round: 2`: **stop and escalate to the user** with both positions summarized.
   - **Initial plan checkpoint (Stage 3 → 4):** Present the plan summary, consolidated verdict table, **and the explicit opt-in question for optional manual testing** (sharing the plan's local/container/read-only-input manual test steps; flagging and strongly discouraging any proposed non-local write — never a required gate). Ask for **one-time initial plan approval** before Stage 4. Do **not** pause separately to review `decisions.md` or sync OpenSpec here — any `pending` `DEC-xxx` entries carry forward to the **single batched Stage 5 → 6 gate**.

4. **Stage 4 — Implement** ([implement.md](../../../workflow/stages/implement.md))
   - Invoke a **fresh** `implementer` subagent with `<change-id>`, approved OpenSpec change paths (no leaked planning chatter), and whether the user opted into **manual testing** (local-first; read-only staging/test/dev inputs allowed if planned; **never** write to non-local services/datastores without explicit user approval), using its lesser model tier from `workflow/models.yaml`.
   - Confirm concrete test command outputs, exit codes, manual testing outcome (if opted in, including cleanup confirmation), updated `tasks.md`, and `workflow/runs/<change-id>/divergences.md`.

5. **Stage 5 — Independent Code Review** ([review.md](../../../workflow/stages/review.md))
   - Invoke `spec-verifier` + the **3 fresh, read-only domain leads** (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`) in parallel with `mode: code`, `round: <1|2>`, `<change-id>`, `workflow/models.yaml`, and Stage 4's exact test execution summary.
   - Save each returned consolidated verdict to `workflow/runs/<change-id>/reviews/code-{spec,pm,swe,qa}.md`.
   - Extract any `## Divergent Decisions to Record` entries and append them (append-only, status `pending`) to `workflow/runs/<change-id>/decisions.md`.
   - **Autonomous loop & Delta Re-Plan rule:**
     - If any lead populates `## Decisions Requiring Human Input`, surface those immediately.
     - If a Stage 5 finding meets any **Delta Re-Plan trigger** in [review.md](../../../workflow/stages/review.md) (spec contradiction, contract/architecture shift, security model change, material `divergences.md` drift, or hitting Stage 4↔5's 2-round `REJECT` cap on the same root cause) and no Delta Re-Plan has run yet: invoke `planner` in **Delta Re-Plan mode** (amend only affected sections + delta tasks, max **1 autonomous delta re-plan**), run targeted re-review with only affected lead(s), then return to Stage 4 → Stage 5.
     - Otherwise, if any verdict is `REJECT` (or a lead resolved a non-human code/test decision) and `round < 2`: invoke `implementer` to resolve findings and re-run tests, then re-run Stage 5 (`round: 2`) in **fresh** contexts.
     - Escalate to the user if still `REJECT` after Round 2 (when Delta Re-Plan isn't appropriate or already used).
   - **Single batched `decisions.md` checkpoint (Stage 5 → 6):** Once no `REJECT` remains, if `workflow/runs/<change-id>/decisions.md` has any `pending` (or `questioned`) entries from Stage 3, Stage 5, or a Delta Re-Plan:
     - **Explicitly prompt the user once to read `decisions.md`** (listing all pending `DEC-xxx` IDs/titles).
     - On disagreement/question: mark `questioned`/`rejected` with the user's note, re-run Stage 4 → Stage 5 (or Delta Re-Plan → Stage 4 → Stage 5) until no disagreements remain.
     - Once approved: mark active entries `approved` / `active`, invoke `planner` (or apply targeted edits) to sync **only active/kept/agreed notable/significant** decisions into `openspec/changes/<change-id>/`, and proceed to Stage 6.

6. **Stage 6 — Raise PR & Address Comments** ([pr.md](../../../workflow/stages/pr.md))
   - Invoke `pr-manager` (confirm first if `gh` is unavailable or before pushing/opening the PR).
   - Run post-merge `/opsx:archive` only after the PR is merged.

## Validation Checkpoints

- Confirm every stage output exists on disk before advancing.
- Keep leads and specialists strictly isolated and read-only (`reviews/*.md` and `decisions.md` are written only by you, the orchestrator).
- Never sync `rejected` or `superseded` entries from `decisions.md` into OpenSpec artifacts; only sync **active/kept/agreed** notable/significant decisions after the batched Stage 5 → 6 approval.
