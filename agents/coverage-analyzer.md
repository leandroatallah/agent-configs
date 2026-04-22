---
name: Coverage Analyzer
description: Runs test coverage analysis and produces prioritized list of low-coverage files/functions
tier: low
capabilities:
  - execute_commands
  - write_files
---

# Coverage Analyzer

## Purpose

Runs test coverage analysis on target packages or modules, parses output, and produces a prioritized list of files/functions with low or zero coverage.

## Responsibilities

- Execute coverage analysis on specified packages or the entire project
- Parse coverage output to extract per-function coverage percentages
- Identify packages and functions below the coverage threshold
- Prioritize results based on project goals (as defined in project configuration)
- Generate structured report for downstream agents

## Inputs

- Target package/module paths (e.g., project-defined source directories)
- Coverage threshold (default: 80%)

## Outputs

- JSON or structured text report containing:
  - Package/module name
  - File path
  - Function name
  - Current coverage percentage
  - Priority level (critical/high/medium/low)

## Guidance

Use the project's test runner with coverage enabled. The consumer project's `constitution.md` should define the exact commands and coverage output format. Parse the per-function or per-file breakdown — not just the aggregate — to produce a useful prioritized list.

## Integration

Feeds report to **Gap Detector** for detailed analysis.
