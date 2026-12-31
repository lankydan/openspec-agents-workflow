---
name: design-workflow
description: >-
  Standalone interactive design workflow for larger, novel, or ambiguous
  initiatives. Explores competing architectural/product options, runs a
  6-category premise and risk challenge, optionally maps production-shippable
  milestones or vertical slices, and produces a committed design document in
  docs/designs/<design-id>.md with separate human approval before any OpenSpec
  feature planning begins. Use when the user asks to explore or write a design
  before planning/implementing a feature.
---

# Standalone Design Workflow

Run an interactive, human-in-the-loop design phase following [design.md](../../../workflow/stages/design.md), [vertical-slicing.md](../../../workflow/references/vertical-slicing.md), and [design.md (template)](../../../workflow/templates/design.md).

This workflow is **decoupled from `feature-workflow`** — its deliverable is a **committed** `docs/designs/<design-id>.md` reviewed and approved on its own, which can later feed into one or more `feature-workflow` runs.

## Steps

1. **Load context & models:**
   - Read `workflow/config.yaml`, `workflow/models.yaml`, hierarchical `AGENTS.md` files, and recent active reflections ([learning.md](../../../workflow/stages/learning.md)).
2. **Invoke the dedicated `designer` lead (collates & delegates):**
   - Resolve `designer`'s model from `workflow/models.yaml` (`active_profile` → `tiers.capable`) and invoke `designer` via `invoke_subagent` with the user's initiative brief, `<design-id>`, `workflow/config.yaml`, `workflow/models.yaml`, `workflow/context-sources.md`, and `workflow/references/vertical-slicing.md`.
   - `designer` delegates read-only discovery & challenge in parallel to leaf specialists (`pm-context-scout`, `pm-analyst`, `swe-architect`, `swe-critic`, plus `swe-security`, `swe-perf`, and `qa-test-auditor` as scope warrants), synthesizes one unified mental model, and drafts `docs/designs/<design-id>.md` (`status: draft`).
3. **Interactive option exploration & 6-category challenge:**
   - Relay `designer`'s 2–3 competing options, trade-offs, 6-category challenge (`premise`, `scope`, `implementation`, `risk`, `alternatives`, `specification quality`), and optional milestone/slice map directly to the user.
   - Send every user answer/revision back to the same `designer` conversation (`send_message`) so it preserves full context across iterations.
4. **Optional independent review on high-stakes designs:**
   - For high-stakes designs, optionally launch fresh read-only `pm-reviewer` and/or `swe-reviewer` checks against `docs/designs/<design-id>.md` (passing no `designer` chatter—only the draft path) and route any real tensions back through `designer` and the user.
5. **Dedicated approval & commit:**
   - Iterate with the user until every open question is closed and the user approves; instruct `designer` to set `status: approved`, then commit/PR `docs/designs/<design-id>.md` when the user asks.
   - Do **not** automatically kick off `feature-workflow` Stage 2/4 implementation in the same step unless the user explicitly asks to start planning Milestone 1 / the OpenSpec change next.
