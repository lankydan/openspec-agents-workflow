# Silent First-Run Auto-Bootstrap

Run these checks **silently without asking for confirmation** at the start of `feature-workflow` or `design-workflow` inside `<WORKSPACE_ROOT>` so any brand-new repository works out of the box with zero manual setup:

1. **Ensure `<WORKSPACE_ROOT>/.gitignore` ignores per-change working artifacts:**
   - If `<WORKSPACE_ROOT>/.gitignore` does not exist or does not already ignore `workflow/runs/*`, create/append:
     ```gitignore
     # OpenSpec multi-agent workflow per-change working artifacts
     workflow/runs/*
     !workflow/runs/.gitkeep
     ```

2. **Ensure `<WORKSPACE_ROOT>/openspec/` exists:**
   - If `<WORKSPACE_ROOT>/openspec/config.yaml` **already exists**, leave `<WORKSPACE_ROOT>/openspec/` untouched.
   - If `<WORKSPACE_ROOT>/openspec/config.yaml` is **missing**:
     - Inspect `<WORKSPACE_ROOT>` (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `pom.xml`, `build.gradle*`, `Makefile`, CI workflows, directory tree) to detect the repository's language, framework, test runner, linter, and build commands.
     - If the `openspec` CLI is available (`command -v openspec`), run non-interactive `openspec init` where supported and merge the `rules:` block from `<PLUGIN_ROOT>/workflow/templates/openspec-config.yaml`.
     - Otherwise, create `<WORKSPACE_ROOT>/openspec/config.yaml` directly from `<PLUGIN_ROOT>/workflow/templates/openspec-config.yaml` with the `context:` block pre-filled using the detected stack and verification commands, and create `<WORKSPACE_ROOT>/openspec/specs/.gitkeep` and `<WORKSPACE_ROOT>/openspec/changes/.gitkeep`.
