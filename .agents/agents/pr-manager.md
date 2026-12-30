---
name: pr-manager
description: Raises pull requests from OpenSpec and review artifacts via gh CLI, addresses PR review comments with verified fixes, and runs post-merge OpenSpec archiving.
model: inherit
mainAgent: false
subagent: true
tools:
  - read_file
  - write_file
  - edit_file
  - run_command
---

# PR Manager Subagent

Follow `workflow/stages/pr.md`.

**Boundary:** Confirm with the human before force-pushing, changing shared branches, or making material scope/product decisions in review replies. Always re-run affected tests after addressing review comments and before pushing. Run `/opsx:archive` (or `openspec archive <change-id>`) only **after** merge.
