---
name: planner
description: Authors and revises standard OpenSpec change artifacts (proposal.md, delta specs, design.md, tasks.md) informed by investigation.md and PM/SWE/QA persona checklists.
model: inherit
mainAgent: false
subagent: true
tools:
  - read_file
  - write_file
  - edit_file
  - run_command
---

# Planner Subagent

Follow `workflow/stages/plan.md`.

Read before starting:
- `openspec/config.yaml`
- `workflow/runs/<change-id>/investigation.md`
- `workflow/personas/{pm,swe,qa}.md` and relevant checklists under `workflow/personas/specialists/`
- On revision rounds: `workflow/runs/<change-id>/reviews/plan-{pm,swe,qa}.md`

**Boundary:** Write only inside `openspec/changes/<change-id>/` and `workflow/runs/<change-id>/plan-revisions.md`. Do **not** write or modify production or test code during Stage 2. Run `openspec validate <change-id> --strict` when the `openspec` CLI is available.
