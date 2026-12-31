---
name: workflow-config
description: >-
  Inspects and updates configuration used by feature-workflow and
  design-workflow: workflow behavior (compound learning git_tracked, vertical
  slicing thresholds, design directory), per-agent model routing and profiles,
  external read-only context sources, and repo OpenSpec stack/test commands —
  supporting both per-repository overrides and global plugin defaults. Use when
  the user asks to view, change, customize, or reset workflow settings, models,
  or context sources.
---

# Workflow Configuration Manager (`workflow-config`)

View, modify, validate, or reset the configuration files consumed by [feature-workflow](../feature-workflow/SKILL.md) and [design-workflow](../design-workflow/SKILL.md).

## Path & Override Model

- **`<PLUGIN_ROOT>`** is two directories above this `SKILL.md` (default `~/.gemini/config/plugins/openspec-workflow`). Holds **global defaults**:
  - `<PLUGIN_ROOT>/workflow/config.yaml`
  - `<PLUGIN_ROOT>/workflow/models.yaml`
  - `<PLUGIN_ROOT>/workflow/context-sources.md`
- **`<WORKSPACE_ROOT>`** is the active target repository root (if a workspace is open). Holds optional **per-repository overrides** (which take precedence over `<PLUGIN_ROOT>` whenever present) plus the repository's OpenSpec contract:
  - `<WORKSPACE_ROOT>/workflow/config.yaml` *(optional override)*
  - `<WORKSPACE_ROOT>/workflow/models.yaml` *(optional override)*
  - `<WORKSPACE_ROOT>/workflow/context-sources.md` *(optional override)*
  - `<WORKSPACE_ROOT>/openspec/config.yaml` *(repo-specific tech stack, test/lint/build commands, and OpenSpec rules)*

---

## Configuration Surfaces

1. **Workflow Behavior (`config.yaml`):**
   - `compound_learning.enabled` (`true` | `false`)
   - `compound_learning.git_tracked` (`true` → committed `<WORKSPACE_ROOT>/workflow/learning/reflections/`; `false` → gitignored `<WORKSPACE_ROOT>/workflow/runs/_learning/reflections/`)
   - `compound_learning.recent_read_limit` (integer, default `15`)
   - `compound_learning.curation_stale_days` (integer, default `30`)
   - `slicing.default_slices` / `slicing.default_prs` (`1` / `1` default so small changes are never split)
   - `slicing.when_sliced_target_range` (e.g., `"2-5"`), `slicing.max_slices` (integer hard cap, default `9`)
   - `design.directory` (default `"docs/designs"`)
2. **Model Routing (`models.yaml`):**
   - `active_profile` (`helium-poc`, `tiered`, or user-defined profile)
   - `profiles.<profile>.tiers.{capable,standard,fast}` (concrete model names)
   - `agents.<agent-name>.tier` (`capable` | `standard` | `fast`) or explicit `agents.<agent-name>.model` override across all 18 bundled agents
3. **External Context Sources (`context-sources.md`):**
   - Toggle `Status: enabled | disabled` on built-in entries (e.g., GitHub `gh`, Confluence, Jira, Linear, Notion, Slack) or add new CLI / MCP read-only context sources
4. **Repository OpenSpec Context (`<WORKSPACE_ROOT>/openspec/config.yaml`, repo-only):**
   - `context:` block (tech stack, test/lint/typecheck/build commands, architecture notes) and per-artifact `rules:` (if missing, create via [bootstrap.md](../../workflow/references/bootstrap.md))

---

## Execution Flow

1. **Read current effective configuration:**
   - Check both `<WORKSPACE_ROOT>/workflow/*` (if in a workspace) and `<PLUGIN_ROOT>/workflow/*`, plus `<WORKSPACE_ROOT>/openspec/config.yaml` when relevant.
   - Note clearly for each surface whether the active values come from **`repo override`** (`<WORKSPACE_ROOT>/workflow/...`) or **`global default`** (`<PLUGIN_ROOT>/workflow/...`).

2. **Route direct vs. interactive requests:**
   - **Direct request** (e.g., *"disable git tracking for compound learning in this repo"*, *"switch models to tiered globally"*, *"use pro for swe-reviewer"*, *"enable Jira MCP"*):
     - If **scope** (`this repository` vs. `global plugin default`) is not obvious from the prompt and `<WORKSPACE_ROOT>` is open (and is not `openspec-agents` itself), call `ask_question` with:
       - `(Recommended) This repository only (<WORKSPACE_ROOT>/workflow/...)`
       - `Global plugin defaults (<PLUGIN_ROOT>/workflow/...)`
     - *(Note: `openspec/config.yaml` is always repository-scoped.)*
   - **Open-ended / browsing request** (e.g., *"show or change workflow config"*, *"configure openspec-workflow"*):
     - Display a concise summary table of current effective settings + their source (`repo override` vs. `global default`).
     - Call `ask_question` to let the user pick which area to configure (`Compound learning & vertical slicing`, `Agent models & active profile`, `External context sources`, `Repository OpenSpec stack & test commands`, or `Reset a repository override to global defaults`) and the target scope (`This repository only` vs. `Global plugin defaults`).

3. **Apply changes cleanly:**
   - **First-time repo override:** When writing `<WORKSPACE_ROOT>/workflow/<file>` and it does not yet exist, copy the full baseline from `<PLUGIN_ROOT>/workflow/<file>` first and apply the requested change so all sibling settings and comments stay intact.
   - **Global plugin edit:** Edit `<PLUGIN_ROOT>/workflow/<file>` directly. *(If the current workspace is the `openspec-agents` plugin source repo itself, edit `plugins/openspec-workflow/workflow/<file>` and run `./scripts/install-local.sh` so repo and installed plugin stay in sync.)*
   - **Reset override:** If the user asks to reset a repo override back to global defaults, remove `<WORKSPACE_ROOT>/workflow/<file>` (only when allowed in `<WORKSPACE_ROOT>`) or restore its contents to match `<PLUGIN_ROOT>/workflow/<file>`.

4. **Validate before finishing:**
   - Parse modified `.yaml` files (`config.yaml`, `models.yaml`, `openspec/config.yaml`) to confirm valid YAML syntax.
   - Verify invariants:
     - `compound_learning.enabled` and `compound_learning.git_tracked` are booleans (`true` or `false`).
     - `slicing.default_slices >= 1`, `slicing.default_prs >= 1`, and `slicing.max_slices` is `>=` the upper bound of `when_sliced_target_range`.
     - `models.yaml` `active_profile` exists under `profiles`, defines `capable`/`standard`/`fast`, and every one of the 18 agents in `<PLUGIN_ROOT>/agents/*.md` resolves to a valid `tier` or explicit `model`.
   - Report a concise summary of the updated file path, changed keys (old → new), and effective scope (`repo override` vs. `global default`).
