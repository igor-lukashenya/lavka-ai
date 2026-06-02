---
name: investigate-design-and-implement-api
description: End-to-end API lifecycle - resolve workspace, investigate and save research to the Knowledge Base, design and save design docs, generate Jira tickets, plan the API implementation, implement backend changes, write backend tests, and validate. Use when you want one automated API-only flow from discovery through delivery. Provide a project name and feature description.
---

## cr3w-workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

## cr3w-scout

output: investigation.md
progress: true

Investigate the feature described in the original task. Use the workspace context to find the right repos, paths, existing patterns, and related implementations, focusing on backend/API behavior.

Original task: {task}

Workspace context:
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

Based on the investigation findings, produce a design document for the feature described in the original task. Focus on backend/API architecture, data flow, contracts, persistence concerns, and integration points. Follow existing patterns found in the investigation and project context.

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

Based on the design document, generate work item tickets (stories/tasks) to implement the designed changes. Break the work into small, implementable backend-focused pieces.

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

Create a detailed implementation plan for the API Track only (no UI). Use the design document as the primary architecture source and the generated Jira tickets as scope checkpoints.

Original task: {task}

Latest context:
{previous}

## cr3w-api-worker

reads: plan.md, design.md, tickets.md
output: api-implementation.md
progress: true

Implement the API Track from the plan. Follow the design and plan exactly, use reference implementations, and follow existing CQRS patterns.

Original task: {task}

Implementation plan:
{previous}

## cr3w-api-test-writer

reads: plan.md, design.md, api-implementation.md
output: api-tests.md
progress: true

Write backend tests for the API implementation. Follow existing test patterns in the repo.

Original task: {task}

Implementation details:
{previous}

## cr3w-feature-validator

reads: investigation.md, design.md, tickets.md, plan.md, api-implementation.md, api-tests.md
progress: true

Run final validation: verify the implemented result matches the investigation/design intent, all planned items exist, builds pass, tests pass, and patterns are followed.

Original task: {task}

Full context:
{previous}
