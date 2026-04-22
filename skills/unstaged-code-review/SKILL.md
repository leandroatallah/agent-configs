---
name: unstaged-code-review
description: Review unstaged changes, explain what changed, suggest improvements, and propose focused commits.
---

# Code Review & Commit Suggestions

Review unstaged changes, explain what changed, suggest improvements, and propose focused commits.

## Workflow

**1. Inspect unstaged changes**

```bash
git diff
git status
```

**2. Explain changes**
For each modified file, summarize:

- What was added, removed, or refactored
- Why the change likely exists (inferred from context)

**3. Suggest improvements**
Look for:

- Missing error handling
- Untested code paths
- Style violations (e.g., `_ = variable` pattern)
- Logic that could be simplified

**4. Suggest commits**
Group related changes into small, focused commits. Prefer [Conventional Commits](https://www.conventionalcommits.org/) format:

```
feat(auth): add token refresh on expiry
fix(parser): correct overflow on large input values
test(service): add parameterized tests for edge cases
refactor(i18n): extract fallback logic to helper
```

## Rules

- One concern per commit — avoid mixing features, fixes, and tests
- Keep commit messages under 72 characters
- Never commit on behalf of the user — only suggest
