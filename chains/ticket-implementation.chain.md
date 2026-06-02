---
name: ticket-implementation
description: Implements a single Jira ticket that already has a design document in the Knowledge Base. Reads existing KB context (feature design + ticket), plans file-level changes, implements, tests, and validates. Provide a project name and ticket number or title.
---

## cr3w-workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

## cr3w-feature-planner

output: plan.md
progress: true

Create a detailed file-level implementation plan for the ticket described in the task.

IMPORTANT: Before planning, read the existing Knowledge Base content:

1. Find the ticket file in the project's Jira Tickets folder (match by number or title)
2. Read the ticket's `feature` frontmatter property to find the linked feature
3. Read the feature's design document from the Documents/ subfolder
4. Use the design document as your primary architecture reference
5. Produce a focused plan covering ONLY the scope of this single ticket

Original task: {task}

Workspace context:
{previous}

## cr3w-ui-worker

reads: plan.md
output: ui-implementation.md
progress: true

Implement the UI changes from the plan. Follow the plan exactly, use reference implementations from the design document, and follow existing patterns in the repo.

If the plan has no UI work, output "No UI changes required for this ticket."

Original task: {task}

Implementation plan:
{previous}

## cr3w-api-worker

reads: plan.md, ui-implementation.md
output: api-implementation.md
progress: true

Implement the API changes from the plan. Follow the plan exactly, use reference implementations, and follow existing CQRS patterns.

If the plan has no API work, output "No API changes required for this ticket."

Original task: {task}

Implementation plan:
{previous}

## cr3w-ui-test-writer

reads: plan.md, ui-implementation.md
output: ui-tests.md
progress: true

Write frontend tests for the UI implementation. Follow existing test patterns in the repo.

If there were no UI changes, output "No UI tests needed."

Original task: {task}

Implementation details:
{previous}

## cr3w-api-test-writer

reads: plan.md, api-implementation.md
output: api-tests.md
progress: true

Write backend tests for the API implementation. Follow existing test patterns in the repo.

If there were no API changes, output "No API tests needed."

Original task: {task}

Implementation details:
{previous}

## cr3w-feature-validator

reads: plan.md, ui-implementation.md, api-implementation.md, ui-tests.md, api-tests.md
progress: true

Run final validation: verify all planned items from the ticket exist, code compiles, tests pass, patterns are followed, and nothing was missed.

Original task: {task}

Full context:
{previous}
