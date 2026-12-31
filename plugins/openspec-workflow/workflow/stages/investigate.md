# Stage 1: Investigate

> **Paths:** Static templates, personas, and references (`workflow/templates/`, `workflow/personas/`, `workflow/references/`) live under `<PLUGIN_ROOT>/`. Config files (`workflow/config.yaml`, `workflow/models.yaml`, `workflow/context-sources.md`) resolve from `<WORKSPACE_ROOT>/workflow/` when present, falling back to `<PLUGIN_ROOT>/workflow/`. Project artifacts (`openspec/`, `docs/designs/`, `workflow/runs/`, `workflow/learning/`, project `AGENTS.md`) always live under `<WORKSPACE_ROOT>/`.

**Goal:** Gather concrete, verified evidence across the **PM**, **SWE**, and **QA** domains (and their focused specialist lenses) *before* planning starts, so the first OpenSpec plan draft already satisfies review criteria.

## Inputs

- User feature/change request (+ optional committed `docs/designs/<design-id>.md`)
- `workflow/config.yaml` (`compound_learning`, `slicing`, `design`)
- Hierarchical `AGENTS.md` files (target service/domain up to repo root) and recent active reflections (`workflow/stages/learning.md`)
- `openspec/config.yaml` and `openspec/specs/`
- `workflow/context-sources.md` (enabled read-only sources)
- Lead personas: `workflow/personas/{pm,swe,qa}.md`
- Specialist checklists: `workflow/personas/specialists/*.md`
- Template: `workflow/templates/investigation.md`

## Rules

- **Strictly read-only** against source code, `openspec/`, and external platforms.
- Prefer **evidence over assumptions**: cite exact file paths, line numbers, spec paths, commit SHAs, PR/issue numbers, and commands.
- Check **every enabled source** listed in `workflow/context-sources.md`. If a source (e.g., `gh`) is unavailable or unauthenticated, record that explicitly using its fallback wording—never omit the check silently.
- Do **not** design the full solution or write production code yet; map facts, constraints, patterns, and risks.

## Steps

1. **Load compound learnings & choose `<change-id>`:**
   - Read `workflow/config.yaml`, hierarchical `AGENTS.md` files walking up from the touched area to repo root, and up to `recent_read_limit` active reflection fragments (`workflow/stages/learning.md`). Read any referenced `docs/designs/<design-id>.md`.
   - Choose/confirm `<change-id>` (short kebab-case slug, e.g., `add-webhook-retries`).
2. **Gather domain evidence** (delegate to focused leaf specialists in parallel when repo/change scope warrants it, or work through each specialist checklist directly for small repos):
   - **PM (`workflow/personas/pm.md`):**
     - `pm-analyst` checklist: living `openspec/specs/`, current behavior (defaults, empty/error states), contradictions, hidden constraints, non-goals.
     - `pm-context-scout` checklist: `openspec/changes/`, `git branch -a`, `git log -n 20 --oneline`, and every enabled external source in `workflow/context-sources.md` (`gh pr list/view`, `gh issue list`, plus any configured MCP sources).
   - **SWE (`workflow/personas/swe.md`):**
     - `swe-architect` checklist: entry points, call paths, modules, existing patterns to reuse, **existing observability stack** (structured logs, metrics, tracing/correlation IDs, alerts), blast radius, migrations/rollback.
     - `swe-security` checklist: trust boundaries, auth/authz, untrusted inputs, secrets/PII, dependency surface.
     - `swe-perf` checklist: hot paths, expected volumes, query/IO bounds, latency constraints.
     - `swe-code-reviewer` checklist: invariants, concurrency/idempotency, error/failure modes.
   - **QA (`workflow/personas/qa.md`):**
     - `qa-test-auditor` checklist: existing test frameworks/commands, local/container startup & read-only staging/dev input-data options (e.g., Kafka topics) for optional manual testing, current coverage in touched area, brittle/low-value tests observed, recommended risk-based test matrix (unit / integration / E2E).
3. **Synthesize output:** Return the complete formatted Markdown using `workflow/templates/investigation.md` (including whether standalone `design-workflow` is recommended first and whether the feature qualifies for vertical slicing per `workflow/references/vertical-slicing.md`; if running as a read-only subagent, the orchestrator saves it to `workflow/runs/<change-id>/investigation.md`).
