# openspec-agents

A reusable multi-agent feature-development workflow built on **OpenSpec**, designed for **Google Antigravity** (App, IDE, and `agy` CLI) with a harness-agnostic `workflow/` core that can later be migrated to other agent platforms.

## Architecture

- **`openspec/`** — Standard, unmodified `spec-driven` OpenSpec directory. Your agents call OpenSpec directly (`proposal.md`, delta `specs/`, `design.md`, `tasks.md`, `openspec validate --strict`, `/opsx:archive`) rather than OpenSpec delegating to agents.
- **`workflow/`** — Harness-agnostic core:
  - `models.yaml` — Single configurable per-agent model matrix (`active_profile: helium-poc` keeps every agent on **Gemini Helium** for this POC; `capable` tier for leads/planners/reviewers, `standard`/`fast` tiers for implementation, scouts, and mechanical roles).
  - `context-sources.md` — Pluggable read-only external context registry (GitHub via `gh` enabled for this POC; add Confluence, Jira, Linear, Notion, etc. here).
  - `personas/` — Overarching domain leads (`pm.md`, `swe.md`, `qa.md`) + `specialists/` (`pm-analyst`, `pm-context-scout`, `swe-architect`, `swe-code-reviewer`, `swe-security`, `swe-perf`, `swe-critic`, `qa-test-auditor`, `qa-verifier`).
  - `stages/` — Step-by-step procedures for each stage.
  - `templates/` — Output templates for `investigation.md`, consolidated review verdicts (`APPROVE` | `COMMENT` | `REJECT`, with specialist adjudication & selective human escalation), and `decisions.md` (append-only, non-git-tracked log of divergent lead-resolved decisions).
  - `runs/<change-id>/` — Working artifacts per change (gitignored by default), including `decisions.md`.
- **`.agents/`** — Thin Antigravity wrappers (`agents/`, `skills/feature-workflow/`, `rules/`) containing only frontmatter, tool permissions, and pointers to `workflow/`.

## Hierarchy (Domain Leads → Isolated Specialists)

Keeping `pm`, `swe`, and `qa` as overarching leads above narrow specialist subagents avoids conflicting feedback/ping-pong while keeping each specialist's context focused and unbiased (bounded at depth 2):

- **`pm-reviewer` (Lead)** → `pm-analyst`, `pm-context-scout`
- **`swe-reviewer` (Lead)** → `swe-architect`, `swe-code-reviewer`, `swe-security`, `swe-perf`, `swe-critic`
- **`qa-reviewer` (Lead)** → `qa-test-auditor`, `qa-verifier`

Leads adjudicate disagreements (e.g., `swe-architect` vs. `swe-critic` YAGNI) using shared domain context and only populate **Decisions Requiring Human Input** when a call genuinely requires human judgment. When a lead resolves a point that leaf specialists couldn't decisively settle **and** it **diverges from the original plan**, the orchestrator appends it to the non-git-tracked `workflow/runs/<change-id>/decisions.md` and loops autonomously rather than pausing mid-flight. You review all accumulated `decisions.md` entries **once in a single batch at the Stage 5→6 gate** (before raising the PR). Only **active/kept/agreed notable/significant** decisions are synced back into `openspec/changes/<change-id>/` after your approval.

## Workflow (6 Stages)

1. **Investigate** — PM, SWE, and QA lenses (delegating to focused leaf specialists when scope warrants) gather codebase evidence, living specs, test harnesses, and ongoing external work (e.g., GitHub PRs/issues) → `workflow/runs/<change-id>/investigation.md`.
2. **Plan** — Drafts standard OpenSpec change artifacts (`openspec/changes/<change-id>/`) informed by `investigation.md` and the persona checklists, then validates with `openspec validate <change-id> --strict`.
3. **Independent Plan Review** — Fresh, read-only domain leads (`pm-reviewer`, `swe-reviewer`, `qa-reviewer`) delegate to isolated specialists in parallel, adjudicate conflicts, and return consolidated verdicts. Stage 2↔3 loops autonomously for **both** `REJECT` findings and non-human lead-resolved divergent decisions (max 2 auto-revision rounds; divergent decisions logged as `pending` in `decisions.md`). Stage 3→4 pauses once for your **initial plan approval** and asks whether you want **optional manual testing** executed in Stage 4 (not a required gate) — no separate `decisions.md` stop yet.
4. **Implement** — Fresh `implementer` session (lesser model tier) consumes `tasks.md`, implements functional and test code, loops until tests pass, runs **optional local-first manual testing** if you opted in (containers or direct start; read-only staging/test/dev inputs allowed; **never** writes to non-local services/datastores without explicit approval, strongly discouraged), cleans up started processes/containers, and records any plan divergences in `divergences.md`.
5. **Independent Code Review (+ optional Delta Re-Plan)** — `spec-verifier` checks behavior against OpenSpec (`/opsx:verify` semantics), and the hierarchical domain leads + specialists review `git diff`, test outputs, and divergences. Stage 4↔5 loops autonomously (max 2 rework rounds); plan-breaking issues trigger at most **1 scoped Delta Re-Plan** (amending only affected sections + targeted lead re-review). At the **single batched Stage 5→6 gate**, you're prompted to review all `pending` `decisions.md` entries (Stage 3 + Stage 5 + Delta Re-Plan). Disagreements loop back; once approved, **only active/kept/agreed notable/significant** entries sync into OpenSpec before Stage 6.
6. **Raise PR & Address Comments** — Opens a PR with `gh`, resolves review threads, re-runs affected tests, and archives the OpenSpec change after merge (`/opsx:archive`).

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
