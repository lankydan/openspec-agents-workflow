---
date: "<YYYY-MM-DD>"
change_id: "<change-id>"
scope: "<repo | domain:<name> | service:<path> | workflow>"
signal: "<context | instruction | workflow | failure>"
promoted: "pending"
---

# Reflection: `<short-title>`

- **Task:** <one-sentence summary of what was built or reviewed>
- **Stage / Agent:** `<stage and agent where the insight surfaced>`
- **Evidence:** `<file:line, commit SHA, PR #, or command output>`

## Surprise

<What was unexpected, non-obvious, or went wrong despite following existing specs and AGENTS.md.>

## Structural Fix Candidate *(check before proposing prose)*

- **Can structure enforce this?** `<yes — deterministic | partial | no — requires judgment>`
- **Proposed mechanism:** `<linter rule / type / test helper / CI check / openspec/config.yaml rule, or "None">`

## Proposed `AGENTS.md` / Spec Entry *(human-curated — do NOT auto-apply)*

- **Target Path (narrowest true scope):** `<e.g., services/payments/AGENTS.md | AGENTS.md | openspec/specs/...>`
- **Draft Entry (1–3 lines):**
  > `<GOTCHA | ARCH_DECISION>: <concise rule and why>`

## Workflow Observability Metadata *(best-effort; use `"unknown"` if unavailable)*

- **Model profile:** `<e.g., helium-poc>`
- **Delivery shape:** `<1 slice / 1 PR | N sub-slices / 1 PR | Slice k of N (multi-PR) | Milestone Mk change-id>`
- **Stage 3 plan-review rounds:** `<1 | 2>`
- **Stage 5 code-review rounds:** `<1 | 2>`
- **Delta Re-Plan triggered:** `<yes | no>`
- **Divergent lead decisions (`decisions.md`):** `<count>`
