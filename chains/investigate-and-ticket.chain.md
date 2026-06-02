---
name: investigate-and-ticket
description: Clarify requirements, investigate codebase, design the solution with architectural review, generate structured tickets, and save them.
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

Research the feature described below. Use the workspace context from the previous step to find the right repos and paths - do not spend time resolving workspace config yourself.

Focus on:
- Files that need to change
- Existing patterns to follow
- Related code for context
- Reference implementations for similar features
- Acceptance criteria hints (what would "done" look like)

Task: {task}

Workspace context:
{previous}

## cr3w-designer
reads: investigation.md
output: design.md
progress: true

Based on the investigation findings, produce a design document for the feature described in the original task. Include architecture decisions, component breakdown, data model changes, and implementation order. Follow existing patterns found in the investigation.

Do NOT save the design to the Knowledge Base - just output the design document as text. The tickets generated from this design are the final artifact.

Original task: {task}

Investigation findings:
{previous}

## cr3w-ticket-generator
reads: investigation.md, design.md

Generate structured work item tickets from the design document. Break the work into small, implementable pieces. Apply ticket templates and rules. Estimate complexity. Write clear acceptance criteria.

Do NOT explore code - use the design document and investigation findings as-is.

Task: {task}

Design document:
{previous}

## cr3w-ticket-saver
progress: true

Save the generated ticket(s) to the knowledge base. Resolve the output path from workspace config, determine the next ticket number, add frontmatter, and write the file(s).

Ticket content to save:
{previous}
