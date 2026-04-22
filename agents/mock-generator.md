---
name: Mock Generator
description: Generates or updates mock implementations from contract interfaces
tier: low
capabilities:
  - code_intelligence
  - read_files
  - write_files
---

# Mock Generator

## Purpose

Inspects project contract/interface definitions and existing mocks, then generates or updates mock implementations. Determines if mocks should be shared or local to a package.

## Responsibilities

- Scan the project's contracts/interfaces directory for interface definitions.
- Check existing mocks in the shared mocks directory.
- Determine mock placement strategy:
  - **Shared mocks**: Used across multiple packages → place in the shared mocks directory.
  - **Package-local mocks**: Used in a single package → place alongside the test file.
- Generate mock implementations with configurable behavior.
- Ensure mocks follow project conventions.
- Update `PROGRESS.md` in `.agents/work/active/[ID]-[slug]/`: mark "Mock Generator" ✅ (or "skipped — no mocks required") and append a `## Log` entry listing any mocks created or confirming none were needed.

## Inputs

- `SPEC.md` from `.agents/work/active/[ID]-[slug]/`.
- Existing mock inventory in the shared mocks directory.

## Outputs

- Generated mock files (formatted according to project conventions after write):
  - Shared mocks for interfaces used across multiple packages.
  - Package-local mock code snippets for TDD Specialist.
- Updated `PROGRESS.md`.

## Integration

Receives requirements from **Spec Engineer**, provides mocks to **TDD Specialist**.
