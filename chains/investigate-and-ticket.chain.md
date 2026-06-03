---
name: investigate-and-ticket
description: Clarify requirements, design the solution with codebase exploration and architectural review, generate structured tickets, and save them.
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

## cr3w-designer
output: design.md
progress: true

Explore the codebase and produce a design document for the feature described in the original task. Use the workspace context to find the right repos and paths. Trace data flow, find existing patterns and reference implementations, then design the solution.

Do NOT save the design to the Knowledge Base - just output the design document as text. The tickets generated from this design are the final artifact.

Original task: {task}

Workspace context and refined requirements:
{previous}

## cr3w-ticket-generator
reads: design.md

Generate structured work item tickets from the design document. Break the work into small, implementable pieces. Apply ticket templates and rules. Estimate complexity. Write clear acceptance criteria.

Do NOT explore code - use the design document as-is.

Task: {task}

Design document:
{previous}

## cr3w-ticket-saver
progress: true

Save the generated ticket(s) to the knowledge base. Resolve the output path from workspace config, determine the next ticket number, add frontmatter, and write the file(s).

Ticket content to save:
{previous}
