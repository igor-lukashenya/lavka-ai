---
name: scout-and-ticket
description: Lightweight workflow - scout the codebase, generate a structured ticket, and save it. Three optimized steps with appropriate model tiers for each.
execution: subagent-chain
---

## scout

Research the feature described below. Find the relevant files, patterns, and reference implementations.

Focus on:
- Files that need to change
- Existing patterns to follow
- Related code for context
- Acceptance criteria hints (what would "done" look like)

Task: {task}

## ticket-generator

Generate a structured work item ticket from the scout findings. Apply ticket templates and rules. Estimate complexity. Write clear acceptance criteria.

Do NOT explore code - use the scout findings as-is.

Task: {task}

Scout findings:
{previous}

## ticket-saver

Save the generated ticket content to the knowledge base. Resolve the output path from workspace config, determine the next ticket number, add frontmatter, and write the file.

Ticket content to save:
{previous}
