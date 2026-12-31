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

> **Paths:** Read static workflow guides (`workflow/stages/`, `workflow/personas/`, `workflow/templates/`, `workflow/references/`) from `<PLUGIN_ROOT>` (passed in your prompt; default `~/.gemini/config/plugins/openspec-workflow`). Resolve `workflow/{config.yaml,models.yaml,context-sources.md}` from `<WORKSPACE_ROOT>/workflow/` if present, otherwise `<PLUGIN_ROOT>/workflow/`. All target-repo files (`openspec/`, `docs/designs/`, `workflow/runs/`, `workflow/learning/`, project `AGENTS.md`) live under `<WORKSPACE_ROOT>`.

Follow `workflow/stages/plan.md`.

Read before starting:
- `workflow/config.yaml`, hierarchical `AGENTS.md` files, and recent active reflections (`workflow/stages/learning.md`)
- `workflow/references/vertical-slicing.md` (+ optional committed `docs/designs/<design-id>.md`)
- `openspec/config.yaml`
- `workflow/runs/<change-id>/investigation.md`
- `workflow/personas/{pm,swe,qa}.md` and relevant checklists under `workflow/personas/specialists/`
- On revision rounds: `workflow/runs/<change-id>/reviews/plan-{pm,swe,qa}.md`

**Session lifecycle & boundary:** Your session persists across the initial Stage 2 run, Stage 3 revision rounds, Stage 5 Delta Re-Plans, and Stage 5→6 OpenSpec syncs for `<change-id>`. Write only inside `openspec/changes/<change-id>/` and `workflow/runs/<change-id>/plan-revisions.md`. Do **not** write or modify production or test code during Stage 2. Run `openspec validate <change-id> --strict` when the `openspec` CLI is available.
