# OpenSpec Multi-Agent Workflow Plugin

An OpenSpec-native hierarchical multi-agent workflow plugin for **Google Antigravity** (App, IDE, and `agy` CLI).

## Included Skills

- **`feature-workflow`** — End-to-end 6-stage feature lifecycle (**Investigate → Plan → Independent Plan Review → Implement → Independent Code Review → Raise PR & Compound Learning**) with silent first-run `openspec/` + `.gitignore` bootstrapping, autonomous rework loops, a single batched `decisions.md` human gate, slice-scoped `implementer` handovers, application & workflow observability, optional local-first manual testing, and `INV-1` compound learning.
- **`design-workflow`** — Standalone interactive design phase (also auto-bootstrapping silently on first run) owned by a dedicated **`designer`** lead agent (delegating to read-only specialists) that explores 2–3 competing options, runs a 6-category premise/risk challenge, optionally maps milestones or vertical slices, and commits `docs/designs/<design-id>.md` with separate human approval.
- **`workflow-config`** — Inspects, modifies, validates, or resets all workflow configuration (`config.yaml`, `models.yaml`, `context-sources.md`, and repo `openspec/config.yaml`) at either **per-repository override** scope or **global plugin default** scope.

## Bundled Subagents (18)

- **Write / Execution (3):** `planner` (persistent across a `<change-id>`), `implementer` (1 session per PR/slice + concise `handovers/`), `pr-manager`
- **Design & Domain Leads (5):** `designer`, `investigator`, `pm-reviewer`, `swe-reviewer`, `qa-reviewer`
- **Read-Only Leaf Specialists (10):** `pm-analyst`, `pm-context-scout`, `swe-architect`, `swe-code-reviewer`, `swe-security`, `swe-perf`, `swe-critic`, `qa-test-auditor`, `qa-verifier`, `spec-verifier`

## Per-Repository Overrides (Optional)

All static personas, stage guides, and templates run directly from this plugin. Any repository can optionally override defaults by placing one or more of these files in `<repo>/workflow/`:
- `workflow/config.yaml` (`compound_learning.git_tracked: true | false`, `slicing`, `design.directory`)
- `workflow/models.yaml` (`active_profile` and per-agent model tiers)
- `workflow/context-sources.md` (enabled external MCP / CLI sources such as GitHub, Confluence, Jira, Linear, Notion, or Slack)

## Guidance & Inspiration

Parts of the vertical slicing (`carpaccio`), 6-category premise challenge (`advocatus-diaboli`), compound learning (`INV-1` one-file-per-entry reflections), and workflow observability patterns are guided and inspired by [Habitat-Thinking/ai-literacy-superpowers](https://github.com/Habitat-Thinking/ai-literacy-superpowers).
