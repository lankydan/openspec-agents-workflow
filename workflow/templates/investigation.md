# Investigation: `<change-id>`

- **Feature / Request:** <concise summary>
- **Date:** <YYYY-MM-DD>
- **Base branch / commit:** `<branch>@<sha>`
- **Sources checked:**
  - Local repo & OpenSpec: `<checked | notes>`
  - GitHub (`gh`): `<checked | unavailable — reason>`
  - Additional enabled sources from `workflow/context-sources.md`: `<list each & status>`

## Summary

<3–5 sentences summarizing what needs to change, the main architectural finding, and the top risk or constraint.>

## PM Context

### Problem & Intent ("Why")
- <user/business problem and success definition>

### Existing Behavior & Living Specs
- <relevant `openspec/specs/...` links and current behavior, including defaults, empty states, and error states>

### Contradictions & Hidden Constraints
- <any conflict with existing behavior/specs, backward-compatibility constraints, or explicit non-goals>

### Ongoing Work Check
| Source | Ref (PR / Issue / Branch / Change) | Status | Potential Overlap / Impact |
| :--- | :--- | :--- | :--- |
| `<github/local/etc.>` | `<ref>` | `<open/active>` | `<none | detail>` |

## SWE Context

### Architecture & Affected Files
- `<path/to/file>:<line>` — <role in flow>

### Existing Patterns to Reuse
- `<path/to/helper>` — <what to reuse instead of writing new code>

### Performance Constraints
- <hot paths, query/IO bounds, latency/memory considerations, or "None identified — reason">

### Security Boundaries
- <auth/authz checks, user inputs, injection/secret/PII/dependency surfaces, or "None identified — reason">

### Correctness, Failure Modes & Maintainability
- <invariants, error paths, concurrency/idempotency, migrations, blast radius, rollback>

## QA / Test Context

### Existing Test Architecture
- Unit: `<framework + command>`
- Integration: `<framework + command | none>`
- E2E: `<framework + command | none>`
- Local / Manual runtime: `<how to start app/containers (e.g., docker compose, CLI), local/live read-only dependencies, and staging/test/dev input data sources (e.g., Kafka topics, snapshots) | unknown>`

### Existing Coverage in Touched Area
- `<test file>` — <behaviors covered>

### Low-Value or Brittle Tests Observed
- `<test file/name>` — <why it is brittle/low-value, or "None observed">

### Recommended Risk-Based Test Matrix
| Requirement / Scenario | Unit | Integration | E2E | Rationale |
| :--- | :---: | :---: | :---: | :--- |
| `<scenario>` | `<yes/no>` | `<yes/no>` | `<yes/no>` | `<why this level>` |

## Open Questions & Risks

- <unresolved product/technical/test questions to resolve during Planning or with the human>
