---
name: investigate-and-plan
description: Full feature workflow - investigate, save research, design, save design doc, then generate Jira tickets. Provide a project name and feature description.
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
reads: investigation.md
output: design.md
progress: true

Based on the investigation findings, produce a design document for the feature described in the original task. Include the architecture for the new/changed feature. Follow existing patterns found in the investigation.

Original task: {task}

Investigation findings:
{previous}

## cr3w-design-recorder

reads: investigation.md, design.md
progress: true

Save the design document to the Knowledge Base in the project's Notes/ folder (flat structure). Include feature wikilink in frontmatter.

Original task: {task}

Design document to record:
{previous}

## cr3w-ticket-generator

reads: investigation.md, design.md
output: ticket-content.md
progress: true

Based on the design document, generate work item tickets (stories) to implement the designed changes. Break the work into small, implementable pieces. Apply ticket templates and estimate complexity for each.

Do NOT explore code - use the design document and investigation findings as-is.

Original task: {task}

Design document:
{previous}

## cr3w-ticket-saver

reads: ticket-content.md
progress: true

Save the generated ticket(s) to the knowledge base. Resolve the output path from workspace config, determine the next ticket number, add frontmatter, and write the file(s).

Ticket content to save:
{previous}
