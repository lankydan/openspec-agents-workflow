# Standalone Interactive Design Workflow

> **Paths:** Static templates, personas, and references (`workflow/templates/`, `workflow/personas/`, `workflow/references/`) live under `<PLUGIN_ROOT>/`. Config files (`workflow/config.yaml`, `workflow/models.yaml`, `workflow/context-sources.md`) resolve from `<WORKSPACE_ROOT>/workflow/` when present, falling back to `<PLUGIN_ROOT>/workflow/`. Project artifacts (`openspec/`, `docs/designs/`, `workflow/runs/`, `workflow/learning/`, project `AGENTS.md`) always live under `<WORKSPACE_ROOT>/`.

**Goal:** Collaboratively explore, pressure-test, and commit a high-level technical/product design (`docs/designs/<design-id>.md`) for larger, novel, or ambiguous initiatives—**as its own separate phase and approval cycle**, decoupled from `feature-workflow`.

## When to Use (Standalone, Not a Mandatory Pre-Step)

Run this workflow when a change needs deeper exploration and human back-and-forth *before* locking in OpenSpec task lists, such as:
- Greenfield subsystems or novel interactions with no existing repo pattern to reuse
- Multiple viable architectures with material trade-offs (sync vs. async, push vs. pull, storage/schema choices)
- Cross-service contracts, public APIs, tricky migrations, or breaking behavior changes
- Security/auth-model redesigns
- Multi-milestone initiatives likely to span multiple production-shippable OpenSpec `<change-id>`s

*(Routine or well-understood features go straight to `feature-workflow` without a design doc.)*

## Owner: Dedicated `designer` Lead Persona

This workflow is owned by the **`designer`** agent (`.agents/agents/designer.md`, guided by `workflow/personas/designer.md`). Rather than the orchestrator improvising across disconnected lenses, **`designer`** holds the unified understanding of the initiative—delegating targeted read-only discovery and challenge to leaf specialists (`pm-context-scout`, `pm-analyst`, `swe-architect`, `swe-critic`, plus `swe-security`, `swe-perf`, and `qa-test-auditor` as scope warrants), reconciling conflicts, and interactively authoring `docs/designs/<design-id>.md`.

*(Max recursion depth stays **2**: `design-workflow` orchestrator → `designer` → leaf specialists.)*

## Inputs

- Problem statement / initiative brief from the user
- `workflow/config.yaml` (`design.directory`, `compound_learning`)
- Hierarchical `AGENTS.md` files + recent active reflections (`workflow/stages/learning.md`)
- Living `openspec/specs/` and enabled sources in `workflow/context-sources.md`
- `workflow/references/vertical-slicing.md`
- `workflow/templates/design.md`

## Interactive Steps

1. **Ground in reality (`designer` delegates read-only discovery):**
   - `designer` reads hierarchical `AGENTS.md` + recent reflections, living `openspec/specs/`, and `workflow/context-sources.md`, then delegates in parallel to `pm-context-scout`, `pm-analyst`, `swe-architect` (plus `swe-security`, `swe-perf`, and `qa-test-auditor` as scope warrants) to inspect existing code, observability stack, test harnesses, and overlapping work.
2. **Collate & explore competing options (`designer` synthesis):**
   - `designer` reconciles specialist reports into a single mental model and develops **2–3 genuinely distinct options** (including the simplest viable baseline) with explicit `Pros` / `Cons` trade-off tables, domain/data model impact, security boundaries, and high-level observability direction.
   - Surface unresolved product/technical forks directly to the user for interactive discussion rather than guessing.
3. **Run the 6-Category Adversarial Challenge (`swe-critic` + `designer`):**
   Pressure-test the emerging design across all six categories (skip any category with no evidence-backed objection; do not manufacture outrage):
   1. **`premise`** — Is this solving the right problem, or does an existing mechanism already cover most of it?
   2. **`scope`** — Is the boundary too wide (YAGNI) or missing something essential?
   3. **`implementation`** — Does a chosen structural boundary create downstream traps even if coded cleanly?
   4. **`risk`** — What security, operational, migration, rollback, or failure-mode gaps exist?
   5. **`alternatives`** — Was a materially simpler or more idiomatic option dismissed too lightly?
   6. **`specification quality`** — What ambiguity would cause two engineers (or agents) to build different things?
4. **Optional vertical slicing / milestone map (author's discretion):**
   - Using `workflow/references/vertical-slicing.md`, decide whether high-level slicing adds clarity at the design stage:
     - Outline **production-shippable milestones** (each becoming its own future OpenSpec `<change-id>`), **or**
     - Sketch high-level vertical slices, **or**
     - Explicitly defer implementation slicing to `feature-workflow` Stage 2 (`planner`).
   - Do **not** force low-level file/task checklists into the design doc unless helpful.
5. **Write & iterate on `docs/designs/<design-id>.md`:**
   - Draft using `workflow/templates/design.md` with `status: draft`.
   - Optionally run fresh read-only `pm-reviewer` and `swe-reviewer` passes on large designs.
   - Iterate interactively with the user until every material fork and objection is resolved, then set `status: approved`.
6. **Commit / PR separately:**
   - The approved `docs/designs/<design-id>.md` is **committed to git** (on its own design PR or branch, per user preference).
   - Later `feature-workflow` runs simply take `docs/designs/<design-id>.md` as an input to Stage 1 / Stage 2.
