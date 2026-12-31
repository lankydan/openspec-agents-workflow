# openspec-agents

A reusable multi-agent feature-development workflow built on **OpenSpec**, designed for **Google Antigravity** (App, IDE, and `agy` CLI) with a harness-agnostic `workflow/` core that can later be migrated to other agent platforms.

## Architecture

- **`openspec/`** — Standard, unmodified `spec-driven` OpenSpec directory. Your agents call OpenSpec directly (`proposal.md`, delta `specs/`, `design.md`, `tasks.md`, `openspec validate --strict`, `/opsx:archive`) rather than OpenSpec delegating to agents.
- **`docs/designs/`** — Committed design documents produced by the standalone **`design-workflow`** skill (interactive option exploration, 6-category premise challenge, optional milestone/slice map, separate human approval & commit/PR).
- **`workflow/`** — Harness-agnostic core:
  - `config.yaml` — Workflow settings: `compound_learning.git_tracked` (`true` | `false`), `slicing` defaults (`1 slice / 1 PR` default; `2–5` target / `9` cap when sliced), and `design.directory`.
  - `models.yaml` — Single configurable per-agent model matrix (`active_profile: helium-poc` keeps every agent on **Gemini Helium** for this POC; `capable` tier for leads/planners/reviewers, `standard`/`fast` tiers for implementation, scouts, and mechanical roles).
  - `context-sources.md` — Pluggable read-only external context registry (GitHub via `gh` enabled for this POC; add Confluence, Jira, Linear, Notion, etc. here).
  - `references/vertical-slicing.md` — 3-tier sizing guide, Production-Shippability Rule (separate milestone `<change-id>`s vs. shared `<change-id>` sliced `tasks.md`), and closed 5-lens vertical slicing rules.
  - `personas/` — Overarching domain leads (`designer.md`, `pm.md`, `swe.md`, `qa.md`) + `specialists/` (`pm-analyst`, `pm-context-scout`, `swe-architect`, `swe-code-reviewer`, `swe-security`, `swe-perf`, `swe-critic`, `qa-test-auditor`, `qa-verifier`).
  - `stages/` — Step-by-step procedures (`design.md`, `investigate.md`, `plan.md`, `review.md`, `implement.md`, `pr.md`, `learning.md`).
  - `templates/` — Output templates (`design.md`, `investigation.md`, `review.md`, `decisions.md`, `handover.md`, `reflection.md`).
  - `learning/` — Tracked one-file-per-entry reflection fragments (`reflections/`, `archive/`) used when `compound_learning.git_tracked: true`.
  - `runs/<change-id>/` — Working artifacts per change (gitignored by default), including `decisions.md`, `handovers/` (concise slice-to-slice handovers), and `runs/_learning/` when `compound_learning.git_tracked: false`.
- **`.agents/`** — Thin Antigravity wrappers (`agents/`, `skills/feature-workflow/`, `skills/design-workflow/`, `rules/`) containing only frontmatter, tool permissions, and pointers to `workflow/`.

## Hierarchy (Domain Leads → Isolated Specialists)

Keeping `pm`, `swe`, and `qa` as overarching leads above narrow specialist subagents avoids conflicting feedback/ping-pong while keeping each specialist's context focused and unbiased (bounded at depth 2):

- **`designer` (Lead)** → `pm-context-scout`, `pm-analyst`, `swe-architect`, `swe-critic` *(+ `swe-security`, `swe-perf`, `qa-test-auditor` as scope warrants)* — interactive standalone design (`docs/designs/<design-id>.md`)
- **`pm-reviewer` (Lead)** → `pm-analyst`, `pm-context-scout`
- **`swe-reviewer` (Lead)** → `swe-architect`, `swe-code-reviewer`, `swe-security`, `swe-perf`, `swe-critic`
- **`qa-reviewer` (Lead)** → `qa-test-auditor`, `qa-verifier`

Leads adjudicate disagreements (e.g., `swe-architect` vs. `swe-critic` YAGNI) using shared domain context and only populate **Decisions Requiring Human Input** when a call genuinely requires human judgment. When a lead resolves a point that leaf specialists couldn't decisively settle **and** it **diverges from the original plan**, the orchestrator appends it to the non-git-tracked `workflow/runs/<change-id>/decisions.md` and loops autonomously rather than pausing mid-flight. You review all accumulated `decisions.md` entries **once in a single batch at the Stage 5→6 gate** (before raising the PR). Only **active/kept/agreed notable/significant** decisions are synced back into `openspec/changes/<change-id>/` after your approval.

## Standalone Design Workflow (`design-workflow`, Optional)

For larger, novel, or ambiguous initiatives, run **`design-workflow`** as its own separate session and approval cycle before feature planning. A dedicated **`designer`** lead agent delegates targeted read-only discovery and challenge to leaf specialists, collates all findings into a single mental model, explores 2–3 competing options, runs a 6-category adversarial premise/risk challenge, optionally maps production-shippable milestones or vertical slices, and interactively authors & commits `docs/designs/<design-id>.md` — which can later feed into one or more `feature-workflow` runs.

## Feature Workflow (6 Stages — `feature-workflow`)

1. **Investigate** — Reads hierarchical `AGENTS.md` + recent reflections (+ optional `docs/designs/<design-id>.md`). PM, SWE, and QA lenses gather codebase evidence, existing observability stack, living specs, test harnesses, and ongoing external work → `workflow/runs/<change-id>/investigation.md`.
2. **Plan** — Drafts standard OpenSpec change artifacts (`openspec/changes/<change-id>/`) including explicit **`## Observability`** notes and **Vertical Slicing** (`1 slice / 1 PR` default for small changes; separate milestone `<change-id>`s archived immediately on merge when production-shippable independently, or slice-grouped `tasks.md` for incremental PRs toward one capability), then validates with `openspec validate <change-id> --strict`.
3. **Independent Plan Review** — Fresh, read-only domain leads (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`) delegate to isolated specialists in parallel (auditing vertical slicing, observability, security, perf, YAGNI, and test pyramid), adjudicate conflicts, and return consolidated verdicts. Stage 2↔3 loops autonomously (max 2 rounds; divergent decisions logged as `pending` in `decisions.md`). Stage 3→4 pauses once for your **initial plan approval**, delivery mode confirmation, and **optional manual testing** opt-in.
4. **Implement** — Slice-scoped `implementer` session (fresh per PR/slice, reused across rework rounds within that PR/slice; lesser model tier) executes all slices or `active_slice: S<k>` (consuming `tasks.md` + prior `handovers/S*.md` on `k > 1`), implements code, telemetry, and tests, loops until tests pass, runs **optional local-first manual testing** if opted in (**never** writing to non-local services/datastores without explicit approval), cleans up started processes/containers, logs divergences in `divergences.md`, and writes a concise `handovers/S<k>.md` (`<= 60 lines`) whenever further slices/milestones remain.
5. **Independent Code Review (+ optional Delta Re-Plan)** — `spec-verifier` (scoped to `S1..Sk` on multi-PR changes) + hierarchical domain leads review `git diff`, telemetry safety (no secrets/PII or unbounded metric cardinality), test outputs, and divergences. Stage 4↔5 loops autonomously (max 2 rework rounds; max **1 scoped Delta Re-Plan**). At the **single batched Stage 5→6 gate**, you review all `pending` `decisions.md` entries; once approved, **only active/kept/agreed notable/significant** entries sync into OpenSpec.
6. **Raise PR, Archive & Compound Learning** — Opens a PR with `gh`, resolves review threads, archives immediately on merge for single-PR/milestone `<change-id>`s (or after the final slice `Sn` merges for multi-PR shared `<change-id>`s), and captures at most **one reflection fragment** (`workflow/stages/learning.md`) when a real surprise occurred.

## Compound Learning (`workflow/config.yaml`)

Follows **INV-1 (*agents propose; humans curate*)** with one-file-per-entry fragments so teammates never hit merge conflicts:
- `compound_learning.git_tracked: true` *(default)* → writes to `workflow/learning/reflections/` (checked into git & shared across users).
- `compound_learning.git_tracked: false` → writes to `workflow/runs/_learning/reflections/` (gitignored, local only).
- Humans periodically promote durable insights into structure (linters/tests/`openspec/config.yaml`) or the **narrowest** hierarchical `AGENTS.md` (service → domain → repo root).

## Prerequisites

- **Google Antigravity** (App, IDE, or `agy` CLI)
- **Node.js** (v20.19+ recommended)
- **OpenSpec CLI** *(optional for dry runs, recommended for full workflow)*:
  ```bash
  npm install -g @fission-ai/openspec@latest
  ```
- **GitHub CLI (`gh`)** *(used for ongoing-work checks and PR management)*:
  ```bash
  brew install gh && gh auth login
  ```

## Quick Start

1. Copy `openspec/`, `workflow/`, `.agents/`, and `AGENTS.md` into your target repository (or initialize OpenSpec there with `openspec init` and merge `openspec/config.yaml`).
2. Fill in the project-specific `context` block in `openspec/config.yaml` (stack, test commands, conventions).
3. Enable or add any extra read-only context sources (Confluence, Jira, Linear, etc.) in `workflow/context-sources.md`.
4. Open the repo in Antigravity (or run `agy`) and ask it to run the **`feature-workflow`** skill for a feature or change request.

## Adding External Context Sources

The PM and investigator stages read `workflow/context-sources.md` to discover what platforms you have access to. GitHub (`gh`) is configured by default. To add Confluence, Jira, Linear, Notion, or Slack later, add an entry (CLI command or MCP tool name + what to search + fallback) — no changes to the stage prompts or agents are required.

## Guidance & Inspiration

Parts of the vertical slicing (`carpaccio`), 6-category premise challenge (`advocatus-diaboli`), compound learning (`INV-1` one-file-per-entry reflections), and workflow observability patterns are guided and inspired by [Habitat-Thinking/ai-literacy-superpowers](https://github.com/Habitat-Thinking/ai-literacy-superpowers).
