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

Based on the investigation findings, produce a combined analysis + design document for the feature described in the original task. Include both the current state analysis and the architecture for the new/changed feature in a single cohesive document. Follow existing patterns found in the investigation.

IMPORTANT: Check if this feature already has documents in the Knowledge Base (under Features/{Feature Name}/Documents/). If prior documents exist, read them first and name your file after the new scope/topic. For the first document, name it Initial.md. Update Overview.md with links to the new document. See your "Output - Save to Knowledge Base" instructions.

Original task: {task}

Investigation findings:
{previous}

## jira-writer
reads: investigation.md, design.md
progress: true

Based on the combined analysis and design document, generate Jira tickets (stories) to implement the designed changes. Break the work into small, implementable pieces.

IMPORTANT: Before writing tickets, check existing ticket numbers in the Jira Tickets folder to continue numbering correctly. If the feature already has a Jira Tickets.md index, read it and append new tickets instead of overwriting. See your "Output - Save to Knowledge Base" instructions.

Original task: {task}

Design document:
{previous}
