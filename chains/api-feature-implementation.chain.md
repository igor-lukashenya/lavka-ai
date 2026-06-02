---
name: api-feature-implementation
description: API-only feature implementation lifecycle - research, plan, implement API, write tests, validate. For projects without a UI repo (e.g., Dairy Enteligen). Provide a project name and feature description.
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

Research the feature described in the original task. Focus on the API/backend repo only.

Original task: {task}

Refined requirements and workspace context:
{previous}

## cr3w-feature-planner

reads: research.md
output: plan.md
progress: true

Create a detailed implementation plan for the API Track only (no UI).

Original task: {task}

Research brief:
{previous}

## cr3w-api-worker

reads: plan.md
output: api-implementation.md
progress: true

Implement the API Track from the plan. Follow the plan exactly, use reference implementations, and follow existing CQRS patterns.

Original task: {task}

Implementation plan:
{previous}

## cr3w-api-test-writer

reads: plan.md, api-implementation.md
output: api-tests.md
progress: true

Write backend tests for the API implementation. Follow existing test patterns in the repo.

Original task: {task}

Implementation results:
{previous}

## cr3w-feature-validator

reads: plan.md, api-implementation.md, api-tests.md
progress: true

Run final validation: verify all planned items exist, builds pass, tests pass, and patterns are followed.

Original task: {task}

Full context:
{previous}
