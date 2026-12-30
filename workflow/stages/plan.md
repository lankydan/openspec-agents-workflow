# Stage 2: Plan

**Goal:** Produce (or revise) a team-compliant OpenSpec change in `openspec/changes/<change-id>/` that front-loads PM, SWE, and QA requirements so independent review converges quickly.

## Inputs

- User request + `workflow/runs/<change-id>/investigation.md`
- `openspec/config.yaml` and relevant `openspec/specs/`
- `workflow/personas/{pm,swe,qa}.md` and relevant checklists under `workflow/personas/specialists/`
- *(On revision rounds only)*: `workflow/runs/<change-id>/reviews/plan-{pm,swe,qa}.md` (consolidated domain-lead verdicts)

## Steps

1. **Author standard OpenSpec artifacts** inside `openspec/changes/<change-id>/`:
   - If `openspec` CLI is available, scaffold using OpenSpec (`/opsx:propose` or `openspec` CLI commands compatible with your installed version). Otherwise create the four standard files directly following `openspec/config.yaml` (`schema: spec-driven`).
   - **`proposal.md` (PM lens):**
     - Problem/"why", exact behavior changes, explicit non-goals.
     - Compatibility/contradiction check against living `openspec/specs/` and existing behavior.
     - Ongoing work impact (referencing `investigation.md` and `workflow/context-sources.md`).
   - **`specs/<capability>/spec.md` (PM + QA lens):**
     - Delta requirements explicitly marked `ADDED`, `MODIFIED`, or `REMOVED`.
     - Concrete, testable scenarios covering happy path, boundaries, empty/invalid inputs, and error states.
   - **`design.md` (SWE lens):**
     - Trace directly to real files/patterns from `investigation.md`.
     - **YAGNI:** note simpler alternatives considered and justify any new abstraction/dependency.
     - Explicit **Performance**, **Security**, **Correctness / Failure Modes**, and **Maintainability / Rollback** notes.
   - **`tasks.md` (SWE + QA lens):**
     - Ordered implementation tasks (foundations → integration → cleanup).
     - Explicit test plan aligned with the risk-based matrix: sufficient unit tests, justified integration tests, justified E2E tests, and explicit callouts to avoid/remove low-value or mock-only tests.
     - Concrete targeted and full test-suite verification commands.

2. **Validate OpenSpec structure:**
   - Run `openspec validate <change-id> --strict` if `openspec` CLI is installed.
   - If `openspec` is not installed, verify all four artifacts exist, delta markers are used correctly, and every rule in `openspec/config.yaml` is satisfied—and note `"openspec CLI unavailable — manual validation performed"`.

3. **On revision rounds (after Stage 3 `REJECT`, non-human lead-resolved divergent decisions, or user feedback):**
   - Address every `CRITICAL` and `HIGH` finding (and any `MEDIUM` findings that are cheap, clear improvements), apply any non-human lead-resolved divergent `DEC-xxx` decisions tentatively, and address any `questioned` / `rejected` `DEC-xxx` entries from the user (incorporating their notes).
   - Write a brief **Resolution / Rationale** section in `workflow/runs/<change-id>/plan-revisions.md` mapping each finding ID (e.g., `SWE-H1`) or `DEC-xxx` to the exact edit made—or a reasoned pushback with evidence.
   - Re-run `openspec validate <change-id> --strict` (when available).
   - **Cap:** Maximum **2 auto-revision rounds**. If a reviewer still returns `REJECT` on round 2, stop and escalate to the human with both positions summarized.

4. **Delta Re-Plan mode (Plan Amendment triggered from Stage 5):**
   - Keep already-agreed sections of `proposal.md`, `specs/`, `design.md`, and completed `tasks.md` items **untouched**.
   - Amend **only** the sections affected by the Stage 5 plan-breaking trigger (plus `divergences.md` context) and add/update only the needed delta tasks in `tasks.md`.
   - Record the amendment in `workflow/runs/<change-id>/plan-revisions.md`, re-run `openspec validate <change-id> --strict` (when available), and hand back to **targeted lead review** (only affected domain lead(s)) → Stage 4.
   - **Cap:** Max **1 autonomous delta re-plan** per change before escalating to the human.

5. **Post-approval OpenSpec sync (runs at Stage 5 → 6 batched gate):**
   - After the user reviews the single batched `workflow/runs/<change-id>/decisions.md` (covering Stage 3, Stage 5, and any Delta Re-Plan) and approves all active entries with no disagreements, update `openspec/changes/<change-id>/` (`proposal.md`, delta `specs/`, `design.md`, and/or `tasks.md`) **only** for entries that are **active / kept / agreed** AND marked **notable/significant** (never sync `rejected` or `superseded` entries).
   - Re-run `openspec validate <change-id> --strict` (when available).

6. **Do NOT implement code during Stage 2.** Hand off to Stage 3 (Independent Plan Review) — or targeted lead review + Stage 4 in Delta Re-Plan mode.
