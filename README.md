# openspec-agents-workflow

A reusable, OpenSpec-native hierarchical multi-agent workflow packaged as a native **Google Antigravity** plugin (`openspec-workflow`), keeping a self-contained, harness-agnostic `workflow/` core inside `plugins/openspec-workflow/workflow/` for straightforward porting to other agent runtimes.

## Repository Structure

```text
openspec-agents/
├── scripts/
│   └── install-local.sh                        # Installs/updates ~/.gemini/config/plugins/openspec-workflow/
└── plugins/
    └── openspec-workflow/
        ├── plugin.json                         # Native Antigravity plugin manifest
        ├── README.md                           # Plugin page documentation (not loaded into agent context)
        ├── assets/logo.svg                     # Plugin icon
        ├── rules/AGENTS.md                     # Always-on workflow guardrails
        ├── agents/*.md                         # 18 subagent definitions (max recursion depth = 2)
        ├── skills/
        │   ├── feature-workflow/SKILL.md       # 6-stage OpenSpec feature delivery (auto-bootstraps on first run)
        │   ├── design-workflow/SKILL.md        # Standalone interactive design workflow
        │   └── workflow-config/SKILL.md        # View/edit repo overrides or global defaults
        └── workflow/                           # Harness-agnostic core
            ├── config.yaml                     # Default compound_learning, slicing, and design settings
            ├── models.yaml                     # Default per-agent model matrix (helium-poc active)
            ├── context-sources.md              # Default external context registry (gh enabled)
            ├── references/
            │   ├── bootstrap.md                # Silent first-run openspec/ + .gitignore bootstrap
            │   └── vertical-slicing.md         # 3-tier sizing & Production-Shippability Rule
            ├── personas/                       # 4 leads (designer, pm, swe, qa) + 9 specialists/
            ├── stages/                         # 7 stage guides (design, investigate, plan, review, implement, pr, learning)
            └── templates/                      # 7 templates (openspec-config, design, investigation, review, decisions, handover, reflection)
```

## Installing & Testing in a Separate Repository / Session

### 1. Install (or update) the plugin locally

Run from this repository:

```zsh
./scripts/install-local.sh
```

This syncs `plugins/openspec-workflow/` into `~/.gemini/config/plugins/openspec-workflow/`. Antigravity discovers user plugins under `~/.gemini/config/plugins/` automatically across all sessions (and whenever you tweak prompts in this repo, re-run `./scripts/install-local.sh` to push updates immediately).

### 2. Test in a separate repository session (zero manual setup)

1. Create or open your separate test repository in a **new Antigravity session** (App/IDE or `agy /path/to/test-repo`).
2. **Run a workflow directly** (`openspec/` and `workflow/runs/*` in `.gitignore` are auto-bootstrapped silently on first run if not already present):
   - **6-Stage Feature Delivery:**
     > *"Use `feature-workflow` to build `<feature>`."*
   - **Standalone Design (optional, for larger/ambiguous features):**
     > *"Use `design-workflow` to explore options and write a design doc for `<feature>`."*
   - **View or Change Configuration (models, compound learning, slicing, context sources, or repo stack):**
     > *"Use `workflow-config` to view or change workflow settings."*

### What lives in the plugin vs. your target test repository

| Location | Contents |
| :--- | :--- |
| **Plugin (`~/.gemini/config/plugins/openspec-workflow/`)** | All 18 agents, 3 skills, `rules/AGENTS.md`, personas, stage guides, templates, slicing reference, and default `config.yaml` / `models.yaml` / `context-sources.md` |
| **Target repo (`<your-test-repo>/`)** | `openspec/` (`config.yaml`, `specs/`, `changes/`), `docs/designs/` (when `design-workflow` is used), `workflow/learning/` (when `git_tracked: true` and a reflection is captured), gitignored `workflow/runs/<change-id>/`, and optional overrides in `workflow/{config.yaml,models.yaml,context-sources.md}` |

## Key Capabilities

- **2-Level Domain Hierarchy (`depth <= 2`):** Overarching leads (`designer`, `pm-reviewer`, `swe-reviewer`, `qa-reviewer`) delegate to isolated read-only specialists (`pm-analyst`, `pm-context-scout`, `swe-architect`, `swe-code-reviewer`, `swe-security`, `swe-perf`, `swe-critic`, `qa-test-auditor`, `qa-verifier`) plus `spec-verifier`, adjudicating trade-offs so reviewers never ping-pong.
- **Deterministic Session Lifecycles & Slice Handovers:** `designer` and `planner` persist across re-executions; `implementer` is scoped to **1 session per PR/slice** (reused across rework within that slice) and writes a `<= 60`-line handover (`workflow/runs/<change-id>/handovers/S<k>.md`) for the next slice's fresh `implementer`; reviewers always run **fresh** every round.
- **Option A Autonomous Loops & Batched `decisions.md`:** Stage 2↔3 and Stage 4↔5 loop autonomously (`<= 2 rounds`, confidence-gated `REJECT`s, max `1` scoped Delta Re-Plan); divergent lead-resolved decisions are reviewed **once** at the Stage 5→6 gate before syncing active/notable entries into OpenSpec.
- **3-Tier Vertical Slicing & Multi-PR Strategy:** Defaults to `1 slice, 1 PR`; larger multi-PR work follows the Production-Shippability Rule (Strategy 1 separate milestone `<change-id>`s archived immediately on merge vs. Strategy 2 shared `<change-id>` sliced `tasks.md` archived after the final slice merges).
- **Observability & Optional Local-First Manual Testing:** Mandatory `## Observability` design/review checks (OWASP A09 + metric cardinality) and opt-in local/container manual testing with a strict block on unapproved non-local writes.
- **Configurable Compound Learning (`INV-1`):** `compound_learning.git_tracked: true | false` controls tracked (`workflow/learning/reflections/`) vs. gitignored (`workflow/runs/_learning/reflections/`) one-file-per-entry reflections; agents never auto-edit `AGENTS.md`.

## Prerequisites

- **Google Antigravity** (App, IDE, or `agy` CLI)
- **OpenSpec CLI** *(optional — first-run auto-bootstrap and `planner` fall back cleanly if not installed)*:
  ```zsh
  npm install -g @fission-ai/openspec@latest
  ```
- **GitHub CLI (`gh`)** *(used for ongoing-work checks and Stage 6 PR management)*:
  ```zsh
  brew install gh && gh auth login
  ```

## Guidance & Inspiration

Parts of the vertical slicing (`carpaccio`), 6-category premise challenge (`advocatus-diaboli`), compound learning (`INV-1` one-file-per-entry reflections), and workflow observability patterns are guided and inspired by [Habitat-Thinking/ai-literacy-superpowers](https://github.com/Habitat-Thinking/ai-literacy-superpowers).
