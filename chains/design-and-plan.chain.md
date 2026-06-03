---
name: design-and-plan
description: Designs a feature and generates Jira tickets from existing notes in the Knowledge Base. Use when investigation already exists. Provide a project name and feature name.
---

## cr3w-workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

## cr3w-adr-reader

progress: true
output: kb-context.md

Read all existing Research, ADRs, and Design Documents from the Knowledge Base for the feature mentioned in the task. Do not edit or create any files - return findings only.

Original task: {task}

Workspace context:
{previous}

## cr3w-designer

reads: kb-context.md
output: design.md
progress: true

Based on the existing knowledge base context, produce a design document for the feature described in the original task. Build on existing research and prior design docs.

Original task: {task}

Knowledge base context:
{previous}

## cr3w-design-recorder

reads: kb-context.md, design.md
progress: true

Save the design document to the Knowledge Base in the project's Notes/ folder (flat structure). Include feature wikilink in frontmatter.

Original task: {task}

Design document to record:
{previous}

## cr3w-ticket-writer

reads: kb-context.md, design.md
progress: true

Generate structured work item tickets from the design document and save them to the knowledge base. Break the work into small, implementable pieces. Apply ticket templates, estimate complexity, and write clear acceptance criteria.

Do NOT re-explore the codebase - use the design document and knowledge base context as-is.

Original task: {task}

Design document:
{previous}
