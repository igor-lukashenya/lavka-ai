---
name: investigate-and-plan
description: Full feature workflow - investigate an existing feature, design improvements or new features based on findings, then generate Jira tickets for implementation. Provide a customer name and feature description.
---

## workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

## investigator
output: investigation.md
progress: true

Investigate the feature described in the original task. Use the workspace context from the previous step to find the right repos and paths.

Original task: {task}

Workspace context:
{previous}

## designer
reads: investigation.md
output: design.md
progress: true

Based on the investigation findings, design improvements or a new feature as described in the original task. Follow existing patterns found in the investigation.

Original task: {task}

Investigation findings:
{previous}

## jira-writer
reads: investigation.md, design.md
progress: true

Based on the investigation and architecture design, generate Jira tickets (stories) to implement the designed changes. Break the work into small, implementable pieces.

Original task: {task}

Design document:
{previous}
