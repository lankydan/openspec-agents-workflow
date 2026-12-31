# Vertical Slicing Reference

## Core Rule: Default Is 1 Slice, 1 PR

Do **not** split small or routine changes into multiple slices or multiple PRs (`slicing.default_slices: 1`, `slicing.default_prs: 1` in `workflow/config.yaml`). Slicing exists to protect human review focus and keep context windows sharp on **medium and large** work—never as busywork.

### 3-Tier Sizing Guide

| Change Size | Slices | PR Strategy | Archive Timing (`/opsx:archive`) |
| :--- | :--- | :--- | :--- |
| **1. Small / single-decision *(default)*** | **1 slice** (skip slicing ceremony) | **1 PR** | Immediately post-merge |
| **2. Medium** *(multiple behaviors, comfortable in one reviewable diff)* | **2–4 vertical sub-slices** inside `tasks.md` (`## Slice 1..N`) | **Still 1 PR** (keeps build order end-to-end instead of `DB → API → UI`) | Immediately post-merge |
| **3. Large — Independent Production Milestones** *(Strategy 1)* | **2–5 milestones** (`9` hard cap) | **Separate `<change-id>` + PR per milestone** | **Immediately after each milestone PR merges** (so `openspec/specs/` matches prod) |
| **4. Large — Incremental Multi-PR Feature** *(Strategy 2)* | **2–5 slices** (`9` hard cap) | **Shared `<change-id>`, 1 PR per slice** (`active_slice: S1..Sn`) | **Delayed until the final slice PR merges** |

### Production-Shippability Rule (Strategy 1 vs. Strategy 2 for Multi-PR Work)

Ask one question: **"When this slice merges, does it ship a standalone milestone or notable capability to production?"**
- **YES → Strategy 1 (Separate `<change-id>` per milestone):** Scope the active `openspec/changes/<change-id>/` strictly to **Milestone 1's** production end state (recording `M2..Mn` under `proposal.md` Deferred Milestones / optional GitHub issues, or in `docs/designs/<design-id>.md`). Archive immediately after merge so living `openspec/specs/` never lags behind production.
- **NO (dark-launched, feature-flagged, or internal incremental steps toward one capability) → Strategy 2 (Shared `<change-id>`, sliced `tasks.md`):** Keep unified end-state `proposal.md`, `specs/`, and `design.md` under one `<change-id>`, organize `tasks.md` into `## Slice 1..N` mapping covered spec scenarios, verify cumulative slices `S1..Sk` per PR, and archive once after `Sn` merges.

---

## Closed 5-Lens Priority Order (When Slicing Applies)

Test candidate slices top-down; record the first fitting lens (`lens_used`):

1. **`decision-boundary` *(primary)*:** Contains one material product or architectural decision whose alternatives produce visibly different downstream work.
2. **`acceptance-criterion` *(fallback)*:** One testable Given/When/Then behavior when no major decision fork exists.
3. **`end-to-end` *(mandatory filter)*:** Ships an observable outcome from system edge to system edge for its scope (e.g., request → persistence → telemetry → test). Drop pure internal-plumbing milestones.
4. **`independence` *(ordering modifier)*:** Surfaces whether slices can land independently or require explicit ordering (`Sequencing` note).
5. **`inseparability` *(terminal)*:** Slicing further would harm correctness (atomic migration, security fix, single coherent refactor). Must be **defended in ≥3 sentences** explaining *why* splitting breaks correctness—never merely asserted as `"this is atomic"`.

**Selectivity ceiling:** When a large change qualifies for slicing, aim for **`2–5` slices** (`when_sliced_target_range` in `workflow/config.yaml`) with a hard ceiling of **`9` (`max_slices`)**. Cluster restatements aggressively—three crisp slices beat seven overlapping ones.

---

## Anti-Patterns (`Explicitly not slicing on`)

Never slice horizontally along implementation artifacts:
- **Slicing on layers:** *"PR 1: DB schema, PR 2: service/API, PR 3: UI, PR 4: tests"* — ships nothing observable until the final PR and hides integration bugs until the end.
- **Slicing on files/modules:** *"One slice per file/package"* — code-layout cut, not a behavior cut.
- **Slicing on commits or arbitrary LOC caps:** *"Every slice ≤ 200 LOC"* — reviewer-budget heuristic, not an end-to-end boundary.

---

## Design Workflow vs. Feature Plan Responsibility

- **In Standalone `design-workflow` (`docs/designs/<design-id>.md`):** Slicing is **optional**. The design writer decides whether to sketch high-level milestones / separate future `<change-id>`s or leave execution slicing to Stage 2 Plan—do not force task-level implementation detail into a design doc.
- **In `feature-workflow` Stage 2 (`planner`):** Mandatory evaluation for medium/large features because slicing directly governs Stage 4 implementation order and PR boundaries.
- **In `feature-workflow` Stage 4 (`implementer`) — Per-Slice Session & Handover:** Each PR/slice runs in its own isolated `implementer` session (reused across rework rounds *within* that PR/slice, never across multiple PRs/slices). Before completing any non-final slice `S<k>` (or milestone `M<k>`), `implementer` writes a concise handover (`<= 60 lines`) to `workflow/runs/<change-id>/handovers/S<k>.md` (or `M<k>.md`) using `workflow/templates/handover.md` so `S<k+1>`'s fresh `implementer` pairs `tasks.md` with exact landed entrypoints, seams, and test helpers without re-reading prior slice code.
