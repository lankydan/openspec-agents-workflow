# External Context Sources

This file is the **pluggable registry** of read-only platforms that the **Investigator** and **PM Persona** check for existing product behavior, specs, decisions, and **ongoing work** that could affect or conflict with a change.

> **Read-only rule:** Only execute read/search/list operations against these sources during Investigate, Plan, and Review. Never create, edit, comment on, or close external items.

## Enabled Sources

### 1. Local Repository & OpenSpec (Always Enabled)
- **Type:** Local files + `git` (read-only)
- **Check:**
  - `openspec/specs/` — living source-of-truth specifications
  - `openspec/changes/` — active, unarchived changes that may overlap
  - `git log -n 20 --oneline` — recent work in the repo
  - `git branch -a` — local/remote branches touching the same capability
  - `git diff <base>...HEAD` — current branch changes (in `code` review mode)
- **Fallback:** None needed (local).

### 2. GitHub (Enabled for POC)
- **Type:** CLI (`gh`, read-only subcommands)
- **Check:**
  - `gh pr list --state open --limit 50 --json number,title,headRefName,files,updatedAt` — open PRs that may conflict or change shared behavior
  - `gh pr view <number>` — inspect relevant PR descriptions/diffs when titles or files overlap
  - `gh issue list --state open --limit 50 --json number,title,labels,updatedAt` — active feature requests, known bugs, or planned changes
- **Fallback if `gh` is missing or unauthenticated:** Record `"GitHub source unavailable (<reason>)"` in `investigation.md` and `reviews/*.md`, and rely on local `git branch -a`, `git log`, and `openspec/changes/`. Do **not** silently skip noting the gap.

---

## Optional Sources (Copy & Enable as Needed)

Uncomment or copy one of the blocks below when connecting a tool (via CLI or MCP server) in Antigravity or another harness.

### Confluence (Template — Disabled)
```yaml
id: confluence
enabled: false
access: mcp # or cli
tool_or_cli: "<confluence-mcp-search-tool or cli>"
queries:
  - "Product specs, PRDs, and RFCs matching capability/feature keywords"
  - "Recent architecture decision records (ADRs) mentioning affected systems"
  - "Active initiative pages or roadmap docs with overlapping scope"
fallback: "Note Confluence unavailable; rely on local specs and GitHub."
```

### Jira / Linear (Template — Disabled)
```yaml
id: issue-tracker
enabled: false
access: mcp # or cli
tool_or_cli: "<jira/linear-mcp-or-cli>"
queries:
  - "Open/In-Progress tickets in related epics or components"
  - "Recently closed tickets describing behavioral constraints or regressions"
fallback: "Note issue tracker unavailable; rely on GitHub issues and openspec/changes/."
```

### Notion / Internal Docs (Template — Disabled)
```yaml
id: notion
enabled: false
access: mcp
tool_or_cli: "<notion-mcp-search-tool>"
queries:
  - "Design docs, product briefs, and meeting notes related to the feature"
fallback: "Note Notion unavailable."
```

### Slack / Chat (Template — Disabled)
```yaml
id: slack
enabled: false
access: mcp
tool_or_cli: "<slack-mcp-search-tool>"
queries:
  - "Recent threads mentioning the affected feature, API, or ongoing rollout"
fallback: "Note Slack unavailable."
```

## How to Plug In a New Source

1. Configure access on your machine (authenticate the CLI or add the MCP server in `~/.gemini/config/mcp_config.json` / workspace config).
2. Add an entry under **Enabled Sources** above describing:
   - `access` (`cli` or `mcp`) and exact read-only command/tool name
   - what to search for (product intent, contradictions, in-flight work)
   - explicit fallback wording if the source is temporarily unreachable
3. **No stage or persona edits are required** — `investigate.md`, `plan.md`, and `pm.md` automatically consult every enabled source listed here.
