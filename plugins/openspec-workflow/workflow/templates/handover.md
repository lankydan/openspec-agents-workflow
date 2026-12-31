---
change_id: "<change-id>"
slice: "<S1..Sn | M1..Mn>"
next_target: "<S(k+1) | M(k+1) / next-change-id>"
date: "<YYYY-MM-DD>"
---

# Slice Handover: `<slice>` → `<next_target>`

> **Keep concise (`<= 60 lines`).** Designed to pair directly with `openspec/changes/<change-id>/tasks.md` so the next slice's fresh `implementer` session can start building immediately without re-reading prior diffs or reverse-engineering landed code.

## 1. Landed Summary

- <3-5 bullets on what observable end-to-end behavior shipped in this slice>

## 2. Entrypoints, Contracts & Wiring Ready to Use

- `<path/to/file:line>` — <function/class/route/schema/event/flag wired here and how `<next_target>` plugs into it>

## 3. Seams, Stubs & Guards Left for `<next_target>`

- `<path/to/file:line>` — <intentional extension point, feature flag, or placeholder awaiting `<next_target>` (or `"None"`)>

## 4. Reusable Test & Local Manual-Test Harness

- **Fixtures / helpers added:** `<path/to/test-helper:line>` — <what to reuse instead of rebuilding>
- **Fast targeted test command(s):** `<exact command>`
- **Local / container setup notes:** <any env var, seed command, or read-only input tip discovered in this slice (or `"None"`)>

## 5. Divergences, Decisions & Gotchas Affecting Later Slices

- <only departures from `divergences.md` / `decisions.md` or non-obvious sharp edges that impact `<next_target>` (or `"None — matches design.md & tasks.md as written"`)>

## 6. Post-PR Amendments *(populated in Stage 6 only if PR review changed a handover contract)*

- <`"None"` or exact interface/path adjustment made during PR review>
