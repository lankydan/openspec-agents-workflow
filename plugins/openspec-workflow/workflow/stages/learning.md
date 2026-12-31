# Compound Learning Lifecycle

> **Paths:** Static templates, personas, and references (`workflow/templates/`, `workflow/personas/`, `workflow/references/`) live under `<PLUGIN_ROOT>/`. Config files (`workflow/config.yaml`, `workflow/models.yaml`, `workflow/context-sources.md`) resolve from `<WORKSPACE_ROOT>/workflow/` when present, falling back to `<PLUGIN_ROOT>/workflow/`. Project artifacts (`openspec/`, `docs/designs/`, `workflow/runs/`, `workflow/learning/`, project `AGENTS.md`) always live under `<WORKSPACE_ROOT>/`.

**Goal:** Capture genuine repository, domain, and service surprises across runs so future agents stop repeating mistakes—**without** letting uncurated LLM prose pollute `AGENTS.md`.

---

## 1. Load-Bearing Invariant (INV-1: *Agents Propose; Humans Curate*)

- Agents **NEVER** auto-edit `AGENTS.md` (at any directory level), `openspec/config.yaml`, or plugin rules/skills from reflection runs.
- Uncurated auto-generated memory files degrade agent performance over time; agents write **candidate reflection fragments**, and a human periodically promotes, encodes in structure, or ages them out.

---

## 2. Configurable Git Tracking (`workflow/config.yaml`)

Read `compound_learning` in `workflow/config.yaml` before reading or writing reflections:

| `compound_learning.git_tracked` | Active Reflections Path | Archive Path | Git Behavior |
| :---: | :--- | :--- | :--- |
| **`true` *(default)*** | `workflow/learning/reflections/` | `workflow/learning/archive/<YYYY>/` | **Committed** — shared across teammates and captures real system behavior |
| **`false`** | `workflow/runs/_learning/reflections/` | `workflow/runs/_learning/archive/<YYYY>/` | **Gitignored** via `workflow/runs/*` — personal/local only |

**One-file-per-entry storage:** Every reflection is its own file (`<YYYY-MM-DD>-<change-id>-<slug>.md`) formatted from `workflow/templates/reflection.md`. Two teammates committing reflections concurrently never touch the same file and never hit merge conflicts.

---

## 3. Step A — Capture (End of Stage 6, or After Notable Stage 5 / Delta Re-Plan Surprises)

1. **Selectivity filter (skip routine runs):**
   - Only write a fragment when a **genuine surprise, preventable failure, hidden invariant, or non-obvious domain/service behavior** surfaced (`signal != none`).
   - If the run was routine with nothing novel for future sessions, **write nothing**.
2. **Classify `signal`:**
   - `context` — missing codebase/domain/service convention or hidden invariant
   - `instruction` — a prompt, checklist, or stage instruction caused confusion or missed an issue
   - `workflow` — a process/slicing/review pattern reliably helped or misfired
   - `failure` — a preventable error slipped past an earlier stage (lint, build, test, boundary, migration)
3. **Check *"Encode in Structure First"*:**
   - Before proposing prose for `AGENTS.md`, ask: *"Can a linter rule, type check, test helper, CI check, or `openspec/config.yaml` rule enforce this deterministically?"*
   - Record any deterministic option under `## Structural Fix Candidate`.
4. **Choose narrowest target scope (`scope` & `Target Path`):**
   - `service:<path>` → `<service-or-package>/AGENTS.md` (quirk specific to one service/module)
   - `domain:<name>` → `<domain-dir>/AGENTS.md` or `openspec/specs/<capability>/spec.md` (bounded-context rule)
   - `repo` → `<repo-root>/AGENTS.md` (truly repo-wide convention or build/test rule)
   - `workflow` → `openspec/config.yaml` or `workflow/` (process rule)
5. **Write the fragment** to the active path configured by `compound_learning.git_tracked`, with `promoted: pending`.
6. **Staleness check:** If any active fragment in the configured folder is older than `curation_stale_days` (default `30`), include a 1-line advisory note to the human that reflections are ready for curation.

---

## 4. Step B — Human Curation & Promotion (Periodic)

When a human reviews active reflection fragments:
1. **Prefer structural fixes first** (add the lint rule, type, test, or `openspec/config.yaml` check).
2. **Otherwise promote concise judgment rules** (1–3 lines max, tagged `GOTCHA` or `ARCH_DECISION`) into the **narrowest** `AGENTS.md` path so unrelated services don't pay unnecessary context tokens.
3. Update the fragment's frontmatter `promoted:` field in the same commit:
   - `promoted: "2026-12-31 -> services/billing/AGENTS.md"`
   - `promoted: "2026-12-31 -> openspec/config.yaml"`
   - `promoted: "2026-12-31 -> aged-out (one-off)"`
4. Move promoted/aged-out fragments from `reflections/` into `archive/<YYYY>/`.

---

## 5. Step C — Session-Start Reuse

At the start of **Investigate (Stage 1)**, **Plan (Stage 2)**, **Implement (Stage 4)**, and **Standalone Design**:
1. Read hierarchical `AGENTS.md` files walking from the target directory up to `<repo-root>/AGENTS.md`.
2. Read up to `recent_read_limit` (default `15`) recent active fragments in the configured reflections directory (checking both `workflow/learning/reflections/` and `workflow/runs/_learning/reflections/` if both exist), prioritizing fragments whose `scope` matches the touched service/domain.

---

## 6. Workflow Observability — Watch-For Patterns

Using the compact `Workflow Observability Metadata` recorded on fragments (and `workflow/runs/`), watch for these signals during periodic curation:
- **Stage 5 >> Stage 3 findings:** Implementation reviews keep catching premise/design gaps while Stage 3 passes cleanly → Stage 2/3 planning checklists need tightening.
- **Verdicts collapsing to 100% `APPROVE`:** Reviewers may be rubber-stamping rather than verifying `file:line` evidence.
- **Repeated Delta Re-Plans in the same module:** Missing domain theory or hidden coupling — prime candidate for `<module>/AGENTS.md` or a standalone `docs/designs/` doc.
- **Unpromoted fragments > `curation_stale_days`:** Capture is running, but the curation loop has stalled.
