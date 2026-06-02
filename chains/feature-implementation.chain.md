---
name: feature-implementation
description: Full feature implementation lifecycle - research, plan, implement (UI + API), write tests (UI + API), and validate. Works across any project (NA, DE, Galleon). Provide a project name and feature description.
---

## cr3w-clarifier

output: requirements.md
progress: false

Interview the user relentlessly about every aspect of this request until you reach a shared understanding. Walk down each branch of the discussion and flow tree, resolving dependencies between decisions one-by-one. Produce a structured requirements brief when done.

Original task: {task}

## cr3w-workspace-resolver

reads: requirements.md

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

Refined requirements:
{previous}

## cr3w-scout

output: research.md
progress: true

Research the feature described in the original task. Use the workspace context to find the right repos, patterns, and reference implementations.

Original task: {task}

Refined requirements and workspace context:
{previous}

## cr3w-feature-planner

reads: research.md
output: plan.md
progress: true

Create a detailed implementation plan with file-level specifics. Produce separate UI and API task breakdowns based on the research findings.

Original task: {task}

Research brief:
{previous}

## cr3w-ui-worker

reads: plan.md
output: ui-implementation.md
progress: true

Implement the UI Track from the plan. Follow the plan exactly, use reference implementations, and follow existing patterns.

Original task: {task}

Implementation plan:
{previous}

## cr3w-api-worker

reads: plan.md, ui-implementation.md
output: api-implementation.md
progress: true

Implement the API Track from the plan. Follow the plan exactly, use reference implementations, and follow existing CQRS patterns.

Original task: {task}

Implementation plan:
{previous}

## cr3w-ui-test-writer

reads: plan.md, ui-implementation.md
output: ui-tests.md
progress: true

Write frontend tests for the UI implementation. Follow existing test patterns in the repo.

Original task: {task}

Implementation plan and results:
{previous}

## cr3w-api-test-writer

reads: plan.md, api-implementation.md
output: api-tests.md
progress: true

Write backend tests for the API implementation. Follow existing test patterns in the repo.

Original task: {task}

Implementation plan and results:
{previous}

## cr3w-feature-validator

reads: plan.md, ui-implementation.md, api-implementation.md, ui-tests.md, api-tests.md
progress: true

Run final validation: verify all planned items exist, builds pass, tests pass, patterns are followed, and cross-repo contracts are consistent.

Original task: {task}

Full context:
{previous}
