---
name: weekly-report
description: Generates a weekly engineering report for a customer. Resolves workspace config, scans git logs across all repos, and produces an Obsidian-friendly report. Provide a customer name and optionally a week (e.g. "last week", "W17").
---

## workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

## reporter
progress: true

Generate a weekly engineering report using the resolved workspace context below. Scan git logs for all repos, summarize commits and PRs by project.

Original task: {task}

Workspace context:
{previous}
