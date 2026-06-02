---
name: scout-and-ticket
description: Lightweight workflow - scout the codebase, generate a structured ticket, and save it.
---

## scout
output: investigation.md
progress: true

Research the feature described below. Find the relevant files, patterns, and reference implementations.

Focus on:
- Files that need to change
- Existing patterns to follow
- Related code for context
- Acceptance criteria hints (what would "done" look like)

Task: {task}

## worker
reads: investigation.md
model: github-copilot/gpt-4o
tools: read, ls, write, cr3w_resolve
progress: true

You are a ticket writer. Based on the scout findings, write a work item ticket and save it to the knowledge base.

Process:
1. Use cr3w_resolve with action "project" to get config paths
2. Read .pi/cr3w/workspace.yaml for project key, platform, and knowledge base path
3. Use cr3w_resolve with action "machine" to get vault path if needed
4. List existing tickets to find next number (pattern: NNN-Title.md)
5. Generate the ticket content from scout findings
6. Save with proper frontmatter

Ticket format:
- Title: action-oriented (e.g., "Add bulk import endpoint")
- Include: Description, Background, Technical Notes, Acceptance Criteria, Out of Scope
- Frontmatter: status, tags, generated_by, feature, project, type, complexity, platform, date
- File naming: NNN-Pascal-Case-Title.md
- Complexity: XS (<2h), S (2-4h), M (4-8h), L (1-3d), XL (3+d) - if XL, split into multiple tickets

Do NOT use em dashes. Use hyphens only.

Task: {task}

Scout findings:
{previous}
