---
name: bug-fix
description: Bug fix lifecycle - investigate the bug, identify root cause, implement fix, write regression tests, and validate. Works across any project (NA, DE, Galleon). Provide a project name and bug description (or Jira ticket ID).
---

## workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

## bug-investigator

output: bug-investigation.md
progress: true

Investigate the reported bug. Reproduce the issue by tracing the code path, identify the root cause, and determine which repo(s) and layer(s) need fixing.

Original task: {task}

Workspace context:
{previous}

## bug-planner

reads: bug-investigation.md
output: fix-plan.md
progress: true

Create a targeted fix plan based on the investigation. Specify exact files to change, the fix approach, and regression tests needed.

Original task: {task}

Investigation findings:
{previous}

## bug-fixer

reads: fix-plan.md
output: fix-implementation.md
progress: true

Implement the fix exactly as planned. Change only what's necessary - minimal, surgical fix.

Original task: {task}

Fix plan:
{previous}

## bug-test-writer

reads: bug-investigation.md, fix-plan.md, fix-implementation.md
output: regression-tests.md
progress: true

Write regression tests that would have caught this bug. Cover the exact scenario that was broken plus edge cases around it.

Original task: {task}

Fix details:
{previous}

## feature-validator

reads: fix-plan.md, fix-implementation.md, regression-tests.md
progress: true

Validate the bug fix: verify the fix compiles, tests pass, no regressions introduced, and the fix is minimal (no unrelated changes).

Original task: {task}

Full context:
{previous}
