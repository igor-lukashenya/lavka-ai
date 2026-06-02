---
name: scout-and-ticket
description: Lightweight workflow for well-understood changes - scout the codebase to find relevant files and patterns, then write a ticket with implementation hints. Use when you already know WHAT to build and just need to locate WHERE and capture it as a ticket.
---

## workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

## scout

output: investigation.md
progress: true

Research the feature described in the original task. Use the workspace context from the previous step to find the relevant files, patterns, and reference implementations.

Focus on:
- Files that need to change
- Existing patterns to follow
- Related code for context

Original task: {task}

Workspace context:
{previous}

## story-writer

reads: investigation.md
progress: true

Based on the scout findings, write a work item ticket for the task. Include implementation hints from the scouting (files to change, patterns to follow, reference code).

Keep the ticket focused and actionable - this is a small, well-understood change.

IMPORTANT: Before writing tickets, check existing ticket numbers in the tickets folder to continue numbering correctly.

Original task: {task}

Scout findings:
{previous}
