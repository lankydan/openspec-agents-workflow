# Stage 4: Implement

> **Paths:** Static templates, personas, and references (`workflow/templates/`, `workflow/personas/`, `workflow/references/`) live under `<PLUGIN_ROOT>/`. Config files (`workflow/config.yaml`, `workflow/models.yaml`, `workflow/context-sources.md`) resolve from `<WORKSPACE_ROOT>/workflow/` when present, falling back to `<PLUGIN_ROOT>/workflow/`. Project artifacts (`openspec/`, `docs/designs/`, `workflow/runs/`, `workflow/learning/`, project `AGENTS.md`) always live under `<WORKSPACE_ROOT>/`.

**Goal:** Execute one PR/slice of the approved OpenSpec change in a **slice-scoped `implementer` session** (fresh at the start of each PR/slice, reused across all rework rounds *within* that PR/slice), implementing functional code and high-signal tests until tests pass, recording plan departures, and producing a concise **slice handover** whenever subsequent slices/milestones remain.

## Inputs

- `openspec/changes/<change-id>/{proposal.md,specs/,design.md,tasks.md}` (approved after Stage 3 + human sign-off) + optional `active_slice` (`all` default, or `S<k>` when shipping 1 slice per PR under Strategy 2)
- **Prior slice/milestone handovers *(when `k > 1`)*:** `workflow/runs/<change-id>/handovers/S1..S<k-1>.md` (read `S<k-1>.md` first; or `workflow/runs/<prev-change-id>/handovers/M<k-1>.md` under Strategy 1) — pairs with `tasks.md` so you jump directly to landed entrypoints, seams, and test helpers without re-auditing prior slices' code
- `workflow/config.yaml`, hierarchical `AGENTS.md`, and recent active reflections (`workflow/stages/learning.md`)
- `openspec/config.yaml` (`operations.apply.guidance`)
- `workflow/runs/<change-id>/investigation.md`
- `workflow/runs/<change-id>/reviews/plan-{pm,swe,qa}.md` *(if useful for accepted `MEDIUM`/`LOW` suggestions)*
- *(On rework rounds after Stage 5 `REJECT`, non-human lead-resolved `DEC-xxx` decisions, or user disagreement on `decisions.md`)*: `workflow/runs/<change-id>/reviews/code-{spec,pm,swe,qa}.md` and relevant entries in `workflow/runs/<change-id>/decisions.md`
- **Plan-breaking escalation to Delta Re-Plan:** If fixing a Stage 5 finding requires changing specs, public contracts, architecture, or the security model (see triggers in `workflow/stages/review.md`), do **not** hack around it in code—stop and request a scoped **Delta Re-Plan** (`workflow/stages/plan.md`).

## Rules

- Follow **`/opsx:apply` semantics**: work systematically through `tasks.md` and check off completed items (`[x]`).
- **Keep changes minimal & YAGNI:** Do not introduce unrequested refactors, dead code, speculative abstractions, or unrelated edits.
- **No test cheating:** Never skip, comment out, add `.only`, or weaken assertions just to turn a red suite green. Fix root causes.
- **Manual testing is optional & local-first:** Run manual testing **only when the user opted in during the plan** (or note `"Manual testing: not requested"` / `"skipped — <reason>"`). When run:
  - Heavily favor **local execution** (start the app directly or run it + dependencies in local containers).
  - Read-only **staging/test/dev input data** (e.g., consuming from a staging Kafka topic or snapshot) may be used when specified in the plan.
  - **NEVER write to a non-local service or datastore** unless the user **explicitly approved it** — before asking, call it out clearly, strongly discourage it, and offer a local alternative.
  - Wait for service readiness before probing, capture actual commands/expected/actual output, and **clean up every container/process/temp artifact** you started (even on failure).
- **Prune low-value tests** if flagged in plan review or if you spot redundant/mock-only tests directly in the scope of your change.
- **Track divergences honestly:** Whenever reality forces you to deviate from `design.md`, `specs/`, or `tasks.md`, append a concise entry to `workflow/runs/<change-id>/divergences.md` explaining *what changed*, *why*, and *which persona(s) should re-check it*.

## Steps

1. **Read context, handover & approved plan:** Read hierarchical `AGENTS.md` + recent reflections for touched modules, `openspec/config.yaml`, any prior `handovers/*.md` (when `k > 1`, trust the handover + `tasks.md` and inspect only the exact entrypoints/seams referenced rather than re-reading all previous slice code), and the approved OpenSpec change before editing.
2. **Implement functional code, telemetry & planned tests** slice by slice (either all slices, or strictly `active_slice: S<k>` when in multi-PR mode — keeping `main` safe with no broken half-wired paths):
   - Reuse the repository's existing observability libraries (structured logs without secrets/PII, metrics, trace/correlation-ID propagation).
   - Write unit tests for core logic, branches, boundaries, and error paths.
   - Write integration tests where boundaries (DB, API, auth, wiring) warrant them.
   - Write E2E tests where critical user journeys warrant them.
3. **Repeat-until-pass test loop:**
   - Run targeted tests for the modified area.
   - On failure: diagnose root cause → fix code (or genuinely buggy test expectation) → re-run.
   - Repeat until targeted tests pass cleanly.
4. **Full relevant verification pass:**
   - Run the full relevant test suite, linter, and typecheck/build commands specified in `tasks.md` / `openspec/config.yaml`.
   - Confirm `git status` and `git diff --stat` contain no stray files or unintended edits.
5. **Execute optional manual testing (only if opted in during Stage 3→4 plan approval):**
   - Start local app/containers, connect only to approved local or read-only staging/test/dev inputs, verify readiness, run each planned manual check, capture exact command/expected/actual output, and tear down all started processes/containers.
   - If blocked by missing env/VPN/credentials/docker, report clearly as `"Manual testing skipped — <reason>"` (never fabricate results or fall back to writing to a non-local environment).
6. **Update tracking & slice-handover artifacts:**
   - Ensure completed items in `openspec/changes/<change-id>/tasks.md` (for `all` or `active_slice: S<k>`) are checked off.
   - Update `workflow/runs/<change-id>/divergences.md` (or write `"No divergences from approved plan."`).
   - **Write/refresh slice handover (when subsequent slices `S<k+1>..Sn` or deferred milestones `M<k+1>..Mn` remain):** Write `workflow/runs/<change-id>/handovers/S<k>.md` (or `M<k>.md`) using `workflow/templates/handover.md` (`<= 60 lines`: landed summary, exact `file:line` entrypoints/contracts, seams/flags left for `<k+1>`, reusable test/manual harness, and gotchas/divergences). Keep it updated on any Stage 5 rework round in this session.
7. **Return concrete evidence (evidence-before-claim gate):**
   - Exact commands executed, exit codes, pass/fail/skip counts, summary of changed files, handover path (if written), and manual testing outcome (`not requested` | `passed with evidence + cleanup confirmed` | `failed` | `skipped — <reason>`).
   - Do **not** claim completion if any required automated check failed or was skipped without explicit explanation.
