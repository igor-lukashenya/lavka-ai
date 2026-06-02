---
name: investigate-and-document
description: Investigates how an existing feature works and saves the findings to the Notes folder in the Knowledge Base. Provide a project name and feature to investigate.
---

## cr3w-workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

## cr3w-scout

output: investigation.md
progress: true

Investigate the feature described in the original task. Use the workspace context from the previous step to find the right repos and paths.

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
