---
name: adr-writer
description: Guidelines for writing and maintaining Architecture Decision Records (ADRs).
---

# ADR Writer

## Rules

- **ADRs are append-only**. Never edit an existing ADR. If a decision is superseded, create a new ADR that references the old one.
- ADRs must be written as part of the same story that introduces the decision — not as a follow-up.
- **Workflow Gatekeeper** verifies that ADRs are present for non-obvious design decisions before closing the story.

## When to Write an ADR

Write an ADR whenever the story introduces a non-obvious design decision: a significant trade-off, a constraint, or a choice that future contributors would otherwise question.

## Adding a New ADR

1. Run `ls docs/adr/` to find the next number.
2. Create `docs/adr/ADR-NNN-<short-slug>.md` using the template below.
3. Add a one-line entry to the `docs/adr/` list in `README.md`.

```markdown
# ADR-NNN — <Title>

## Status
Accepted

## Context
<Why this decision was needed.>

## Decision
<What was decided.>

## Consequences
<Trade-offs and implications.>
```
