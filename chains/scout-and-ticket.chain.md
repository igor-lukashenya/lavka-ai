---
name: scout-and-ticket
description: Lightweight workflow - scout the codebase, generate a structured ticket, and save it. Three optimized steps with appropriate model tiers for each.
---

## scout

output: investigation.md
progress: true

Research the feature described in the original task. Find the relevant files, patterns, and reference implementations.

Focus on:
- Files that need to change
- Existing patterns to follow
- Related code for context
- Acceptance criteria hints (what would "done" look like)

Original task: {task}

## ticket-generator

reads: investigation.md
output: ticket-content.md
progress: true

Generate a structured work item ticket from the scout findings. Apply ticket templates and rules. Estimate complexity. Write clear acceptance criteria.

Do NOT explore code - use the scout findings as-is.

Original task: {task}

Scout findings:
{previous}

## ticket-saver

reads: ticket-content.md
progress: true

Save the generated ticket content to the knowledge base. Resolve the output path from workspace config, determine the next ticket number, add frontmatter, and write the file.

Ticket content to save:
{previous}
