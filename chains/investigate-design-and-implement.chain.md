---
name: investigate-design-and-implement
description: End-to-end feature lifecycle - resolve workspace, investigate and save research to the Knowledge Base, design and save design docs, generate Jira tickets, plan implementation, implement UI + API, write tests, and validate. Use when you want one automated flow from discovery through delivery. Provide a project name and feature description.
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

output: investigation.md
progress: true

Investigate the feature described in the original task. Use the workspace context to find the right repos, paths, existing patterns, and related implementations.

Original task: {task}

Refined requirements and workspace context:
{previous}

## cr3w-investigation-recorder

reads: investigation.md
progress: true

Save the investigation report to the Knowledge Base in the project's Notes/ folder (flat structure). Include feature wikilink in frontmatter.

Original task: {task}

Investigation report to record:
{previous}

## cr3w-designer

reads: investigation.md
output: design.md
progress: true

Based on the investigation findings, produce a design document for the feature described in the original task. Include architecture, affected repos, UI/API responsibilities, data flow, and implementation considerations. Follow existing patterns found in the investigation and project context.

Original task: {task}

Investigation findings:
{previous}

## cr3w-design-recorder

reads: investigation.md, design.md
progress: true

Save the design document to the Knowledge Base in the project's Notes/ folder (flat structure). Include feature wikilink in frontmatter.

Original task: {task}

Design document to record:
{previous}

## cr3w-ticket-generator

reads: investigation.md, design.md
output: tickets.md
progress: true

Based on the design document, generate work item tickets (stories/tasks) to implement the designed changes. Break the work into small, implementable pieces and preserve clear UI/API separation when both are involved.

Do NOT explore code - use the design document and investigation findings as-is.

Original task: {task}

Design document:
{previous}

## cr3w-ticket-saver

reads: tickets.md
progress: true

Save the generated ticket(s) to the knowledge base. Resolve the output path from workspace config, determine the next ticket number, add frontmatter, and write the file(s).

Ticket content to save:
{previous}

## cr3w-feature-planner

reads: investigation.md, design.md, tickets.md
output: plan.md
progress: true

Create a detailed implementation plan with file-level specifics. Use the design document as the primary architecture source and the generated Jira tickets as scope checkpoints. Produce separate UI and API task breakdowns aligned to the designed solution.

Original task: {task}

Latest context:
{previous}

## cr3w-ui-worker

reads: plan.md, design.md, tickets.md
output: ui-implementation.md
progress: true

Implement the UI Track from the plan. Follow the design and plan exactly, use reference implementations, and follow existing patterns.

If the plan has no UI work, output "No UI changes required."

Original task: {task}

Implementation plan:
{previous}

## cr3w-api-worker

reads: plan.md, design.md, tickets.md, ui-implementation.md
output: api-implementation.md
progress: true

Implement the API Track from the plan. Follow the design and plan exactly, use reference implementations, and follow existing CQRS patterns.

If the plan has no API work, output "No API changes required."

Original task: {task}

Implementation plan:
{previous}

## cr3w-ui-test-writer

reads: plan.md, design.md, ui-implementation.md
output: ui-tests.md
progress: true

Write frontend tests for the UI implementation. Follow existing test patterns in the repo.

If there were no UI changes, output "No UI tests needed."

Original task: {task}

Implementation details:
{previous}

## cr3w-api-test-writer

reads: plan.md, design.md, api-implementation.md
output: api-tests.md
progress: true

Write backend tests for the API implementation. Follow existing test patterns in the repo.

If there were no API changes, output "No API tests needed."

Original task: {task}

Implementation details:
{previous}

## cr3w-feature-validator

reads: investigation.md, design.md, tickets.md, plan.md, ui-implementation.md, api-implementation.md, ui-tests.md, api-tests.md
progress: true

Run final validation: verify the implemented result matches the investigation/design intent, all planned items exist, builds pass, tests pass, patterns are followed, and cross-repo contracts are consistent.

Original task: {task}

Full context:
{previous}
