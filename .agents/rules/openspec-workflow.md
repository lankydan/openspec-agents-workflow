---
trigger: model_decision
description: Apply when working with OpenSpec artifacts (openspec/) or workflow files (workflow/) in this repository.
---

# OpenSpec Multi-Agent Workflow Rules

- Treat `openspec/changes/<change-id>/` (`proposal.md`, delta `specs/`, `design.md`, `tasks.md`) as the single authoritative plan. Do not create competing plan files.
- Keep working notes, investigations, review verdicts, and divergences under `workflow/runs/<change-id>/` so the standard `spec-driven` OpenSpec layout stays clean.
- Domain-lead reviewers (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`) and leaf specialists (`pm-*`, `swe-*`, `qa-*`, `spec-verifier`) are strictly read-only and must run in fresh contexts; leads adjudicate specialist disagreements and return one consolidated verdict (`APPROVE` | `COMMENT` | `REJECT`) to the orchestrator. Only leads and `investigator` may spawn leaf specialists (max recursion depth = 2).
- Escalate to the human only for genuine human-level decisions (product priority, irreversible trade-offs, residual risk acceptance, or unresolved Round 2 `REJECT`).
- Log any review point that leaf specialists could not decisively resolve, was resolved by a domain lead (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`), **and diverges from the original plan** to the append-only, non-git-tracked `workflow/runs/<change-id>/decisions.md`. Under Option A, Stage 2↔3 and Stage 4↔5 loop autonomously for non-human lead-resolved decisions (with at most 1 scoped Delta Re-Plan from Stage 5); prompt the user **once** in a batched review at the Stage 5→6 gate, repeat on disagreement, and sync **only active/kept/agreed notable/significant** decisions into `openspec/changes/<change-id>/` after approval.
- Resolve subagent models from `workflow/models.yaml` (`active_profile` + per-agent tier; `helium-poc` uses Gemini Helium for this POC, while target profiles route capable models to leads/reviewers and lesser models to implementation/scouts).
- Manual testing is **optional** (ask the user in the plan whether to run it; never a required gate). Favor running locally (containers or direct start), leveraging read-only staging/test/dev input data (e.g., Kafka topics) where useful. **Never write to a non-local service or datastore** unless the user explicitly approves it (call out and strongly discourage).
- Consult `workflow/context-sources.md` for enabled external read-only sources when checking ongoing work or existing product specs; explicitly note any unavailable source rather than skipping silently.
- Cap automated `REJECT` revision loops at 2 rounds before escalating to the human.
