# Agent Guidelines

This repository uses **OpenSpec** as the single source of truth for specifications, plans, and task lists, paired with a **hierarchical multi-agent workflow** under `workflow/`.

## Core Principles

1. **OpenSpec is the contract.** Store official change specs and task checklists only in `openspec/changes/<change-id>/` (`proposal.md`, `specs/`, `design.md`, `tasks.md`). Do not create competing plan files.
2. **Evidence over assumptions.** Cite exact file paths, line numbers, PR/issue numbers, spec headings, and command outputs. Never claim tests passed or a requirement is satisfied without concrete output.
3. **Shared personas, hierarchical independent reviews.** Use `workflow/personas/{pm,swe,qa}.md` and `workflow/personas/specialists/*.md` during investigation and planning so plans front-load the right details. During reviews, domain leads (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`) delegate to isolated leaf specialist subagents, adjudicate conflicts between specialists using shared domain context, and emit **one consolidated verdict** (`APPROVE` | `COMMENT` | `REJECT`).
4. **Escalate only what needs a human — and batch divergent lead decisions (Option A).** Domain leads resolve routine trade-offs (e.g., `swe-architect` vs. `swe-critic`) themselves and escalate upfront only for genuine human-level blockers. Whenever a lead resolves a point that leaf specialists could **not** decisively resolve **and** that resolution **diverges from the original plan**, the orchestrator appends it to the non-git-tracked `workflow/runs/<change-id>/decisions.md` (append-only with `Status`). Stage 2↔3 and Stage 4↔5 loop autonomously for non-human decisions (Stage 3→4 keeps a single initial plan sign-off only; Stage 5 may trigger at most **1 scoped Delta Re-Plan** for plan-breaking issues). The user reviews all `decisions.md` entries **once in a single batch at the Stage 5→6 gate**; disagreements loop back, and **only active/kept/agreed notable/significant** entries are synced into `openspec/changes/<change-id>/` after approval.
5. **Strict read-only reviewer isolation & deterministic session lifecycles.** Neither domain leads nor specialist reviewers edit repository or external files, and reviewers always run in **fresh** contexts every round; only the orchestrator writes `workflow/runs/<change-id>/reviews/*.md` and `workflow/runs/<change-id>/decisions.md`. By contrast, `designer` (within a design run), `planner` (across Stage 2, revisions, Delta Re-Plan, and post-approval sync for `<change-id>`), and `implementer` (**within a single PR/slice**, including its rework loops) keep their sessions across re-executions. Each new PR/slice starts a **fresh `implementer` session** fed by `tasks.md` + a concise `workflow/runs/<change-id>/handovers/<S<k>|M<k>>.md` handover (`<= 60 lines`) from the prior slice. The dedicated `designer` lead writes solely to `docs/designs/<design-id>.md`. Leaf specialists have no `invoke_subagent` tool (max recursion depth = 2).
6. **Minimal, YAGNI changes.** Prefer reusing existing repository patterns and deleting unnecessary code/tests over speculative abstractions or low-value coverage.
7. **Capped loops.** Auto-revision loops after a `REJECT` verdict are capped at **2 rounds** before escalating to the human.
8. **Optional, local-first manual testing & non-local write safety.** Plans include concrete manual testing steps where possible and **explicitly ask the user whether to run manual testing** (never a mandatory gate). Heavily favor local execution (containers or direct start), optionally reading staging/test/dev input data (e.g., Kafka topics). **Never write to a non-local service or datastore** unless the user explicitly allows it — call it out and strongly discourage it first.
9. **Observability, vertical slicing & standalone design.** Default small changes to **1 slice in 1 PR** (`workflow/references/vertical-slicing.md`); slice larger work vertically (separate `<change-id>`s for standalone production-shippable milestones archived immediately on merge, or slice-grouped `tasks.md` with delayed archive — never horizontal `DB → API → UI` layers). Require explicit **Observability** in `design.md` and reviews (no secrets/PII or unbounded metric cardinality). Use the standalone **`design-workflow`** skill (`docs/designs/<design-id>.md`, committed & separately approved) when larger/ambiguous initiatives need interactive design upfront.
10. **Compound learning (INV-1: *agents propose; humans curate*).** Controlled by `compound_learning.git_tracked` (`true` → committed in `workflow/learning/reflections/`; `false` → gitignored in `workflow/runs/_learning/reflections/`) in `workflow/config.yaml`. Agents write one-file-per-entry reflection fragments for real surprises/failures and **never** auto-edit `AGENTS.md`; humans periodically promote durable insights to structure first or to the narrowest hierarchical `AGENTS.md` (service → domain → repo root).

## Key Paths

- OpenSpec config & rules: `openspec/config.yaml`
- Workflow config (compound learning `git_tracked`, slicing, design dir): `workflow/config.yaml`
- Model configuration: `workflow/models.yaml`
- Pluggable external context sources: `workflow/context-sources.md`
- Vertical slicing guide: `workflow/references/vertical-slicing.md`
- Committed standalone designs: `docs/designs/`
- Shared reflection fragments (`git_tracked: true`): `workflow/learning/reflections/`
- Domain lead personas: `workflow/personas/designer.md`, `workflow/personas/pm.md`, `workflow/personas/swe.md`, `workflow/personas/qa.md`
- Specialist personas: `workflow/personas/specialists/`
- Stage procedures: `workflow/stages/`
- Output templates: `workflow/templates/`
- Antigravity skills: `.agents/skills/feature-workflow/SKILL.md`, `.agents/skills/design-workflow/SKILL.md`
