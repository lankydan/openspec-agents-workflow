---
design_id: "<design-id>"
title: "<concise title>"
date: "<YYYY-MM-DD>"
status: "<draft | approved | superseded>"
superseded_by: ""
---

# Design: `<title>`

## 1. Context & Problem ("Why")

- **Problem statement & desired outcome:** <user/system problem and measurable success>
- **Existing baseline & living specs:** <relevant `openspec/specs/`, architecture, and ongoing work checked>
- **Explicit Non-Goals:** <what this design deliberately excludes>

## 2. Competing Options & Trade-Offs

| Option | Summary | Pros | Cons / Costs | Verdict |
| :--- | :--- | :--- | :--- | :---: |
| **Option A** *(simplest baseline)* | <summary> | <pros> | <cons> | `<Chosen | Rejected>` |
| **Option B** | <summary> | <pros> | <cons> | `<Chosen | Rejected>` |

## 3. Chosen Direction & Core Contracts

- **Architectural shape & boundaries:** <key components, data/domain model, state transitions, reusable patterns>
- **External / API / Event contracts:** <high-level interfaces or schema changes — leave low-level task detail to Stage 2 Plan unless clarifying>
- **Migration, Compatibility & Rollback:** <backward compatibility and safe recovery strategy>

## 4. Security & Observability Direction

- **Security & trust boundaries:** <authN/authZ, untrusted inputs, data/PII/secrets protection>
- **Observability:** <key structured logs (no PII/secrets), metrics/SLOs, trace/correlation-ID boundaries, alerts/dashboards — or `"N/A — <reason>"`>

## 5. Premise & Risk Challenge *(6-Category Check)*

| Category (`premise` / `scope` / `implementation` / `risk` / `alternatives` / `specification quality`) | Strongest Objection | Disposition & Rationale |
| :--- | :--- | :--- |
| `<category>` | <evidence-backed challenge> | <how addressed, accepted trade-off, or non-goal> |

## 6. Delivery Milestones / Vertical Slices *(Optional — Author's Discretion)*

> Choose the level of detail appropriate for this design, or write `"Deferred to Stage 2 Plan."`
> If splitting into independently production-shippable milestones, map each to its own future OpenSpec `<change-id>`.

| Milestone / Slice | Production-Shippable Alone? | Future OpenSpec `<change-id>` *(if separate)* | Observable End-to-End Outcome |
| :--- | :---: | :--- | :--- |
| `M1` | `<yes | no>` | `<change-id-m1 | shared>` | <observable outcome> |

## 7. Resolved Decisions & Open Questions

- **Resolved:** <key choices agreed with human>
- **Open (must be empty before `status: approved`):** <none>
