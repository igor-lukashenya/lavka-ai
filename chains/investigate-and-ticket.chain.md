---
name: investigate-and-ticket
description: Clarify requirements, design the solution with codebase exploration and architectural review, generate structured tickets, and save them.
---

## cr3w-workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

## cr3w-clarifier

output: requirements.md
progress: false

Interview the user relentlessly about every aspect of this request until you reach a shared understanding. Walk down each branch of the discussion and flow tree, resolving dependencies between decisions one-by-one. Produce a structured requirements brief when done.

Workspace context is already resolved below - do NOT spend time reading workspace config files yourself. Go straight to asking questions.

Original task: {task}

Workspace context:
{previous}

## cr3w-designer
reads: requirements.md
output: design.md
progress: true

Explore the codebase and produce a design document for the feature described in the original task. Use the workspace context to find the right repos and paths. Trace data flow, find existing patterns and reference implementations, then design the solution.

Do NOT save the design to the Knowledge Base - just output the design document as text. The tickets generated from this design are the final artifact.

Original task: {task}

Refined requirements:
{previous}

## cr3w-ticket-writer
reads: design.md
progress: true

Generate structured work item tickets from the design document below and save them to the knowledge base. Break the work into small, implementable pieces. Apply ticket templates, estimate complexity, and write clear acceptance criteria.

Do NOT re-explore the codebase - use the design document as your sole source of technical context.

Original task: {task}

Design document:
{previous}
