---
name: design-workflow
description: >-
  Standalone interactive design workflow for larger, novel, or ambiguous
  initiatives. Uses a dedicated designer lead agent (delegating to read-only
  specialists) to explore competing options, run a 6-category premise and risk
  challenge, optionally map production-shippable milestones or vertical slices,
  and produce a committed design document in docs/designs/<design-id>.md with
  separate human approval before any OpenSpec feature planning begins.
---

# Standalone Design Workflow

Run an interactive, human-in-the-loop design phase following [design.md](../../workflow/stages/design.md), [vertical-slicing.md](../../workflow/references/vertical-slicing.md), and [design.md (template)](../../workflow/templates/design.md).

This workflow is **decoupled from `feature-workflow`** — its deliverable is a **committed** `<WORKSPACE_ROOT>/docs/designs/<design-id>.md` reviewed and approved on its own, which can later feed into one or more [feature-workflow](../feature-workflow/SKILL.md) runs.

## Path Resolution (`<PLUGIN_ROOT>` vs. `<WORKSPACE_ROOT>`)

1. **`<PLUGIN_ROOT>`** is two directories above this `SKILL.md` file (e.g., `~/.gemini/config/plugins/openspec-workflow`). Read all static procedures, personas, templates, and references from `<PLUGIN_ROOT>/workflow/`.
2. **`<WORKSPACE_ROOT>`** is the active target repository root. Write design docs only to `<WORKSPACE_ROOT>/docs/designs/<design-id>.md` (or `<WORKSPACE_ROOT>/<design.directory>/<design-id>.md` if overridden).
3. **Config override order:** For `config.yaml`, `models.yaml`, and `context-sources.md`, check `<WORKSPACE_ROOT>/workflow/<file>` first; if absent, read `<PLUGIN_ROOT>/workflow/<file>`.
4. **Silent first-run auto-bootstrap:** Follow [bootstrap.md](../../workflow/references/bootstrap.md) silently at startup — if `<WORKSPACE_ROOT>/openspec/config.yaml` is missing, auto-detect the repo's stack/test commands and create `openspec/{config.yaml,specs/,changes/}` without prompting; always ensure `workflow/runs/*` is present in `<WORKSPACE_ROOT>/.gitignore`.

## Steps

1. **Load context & models:**
   - Read resolved `config.yaml`, resolved `models.yaml`, hierarchical `AGENTS.md` files in `<WORKSPACE_ROOT>`, and recent active reflections in `<WORKSPACE_ROOT>` ([learning.md](../../workflow/stages/learning.md)).
2. **Invoke the dedicated `designer` lead (collates & delegates):**
   - Resolve `designer`'s model from `models.yaml` (`active_profile` → `tiers.capable`) and invoke `designer` via `invoke_subagent` with `<PLUGIN_ROOT>`, `<WORKSPACE_ROOT>`, the user's initiative brief, `<design-id>`, and resolved `config.yaml`, `models.yaml`, and `context-sources.md`.
   - `designer` delegates read-only discovery & challenge in parallel to leaf specialists (`pm-context-scout`, `pm-analyst`, `swe-architect`, `swe-critic`, plus `swe-security`, `swe-perf`, and `qa-test-auditor` as scope warrants — passing `<PLUGIN_ROOT>` and `<WORKSPACE_ROOT>`), synthesizes one unified mental model, and drafts `<WORKSPACE_ROOT>/docs/designs/<design-id>.md` (`status: draft`).
3. **Interactive option exploration & 6-category challenge:**
   - Relay `designer`'s 2–3 competing options, trade-offs, 6-category challenge (`premise`, `scope`, `implementation`, `risk`, `alternatives`, `specification quality`), and optional milestone/slice map directly to the user.
   - Send every user answer/revision back to the same `designer` conversation (`send_message`) so it preserves full context across iterations.
4. **Optional independent review on high-stakes designs:**
   - For high-stakes designs, optionally launch fresh read-only `pm-reviewer` and/or `swe-reviewer` checks against `<WORKSPACE_ROOT>/docs/designs/<design-id>.md` (passing `<PLUGIN_ROOT>` and `<WORKSPACE_ROOT>` with no `designer` chatter—only the draft path) and route any real tensions back through `designer` and the user.
5. **Dedicated approval & commit:**
   - Iterate with the user until every open question is closed and the user approves; instruct `designer` to set `status: approved`, then commit/PR `<WORKSPACE_ROOT>/docs/designs/<design-id>.md` when the user asks.
   - Do **not** automatically kick off `feature-workflow` Stage 2/4 implementation in the same step unless the user explicitly asks to start planning Milestone 1 / the OpenSpec change next.
