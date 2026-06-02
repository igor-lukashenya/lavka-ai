---
description: Scout codebase and write a ticket - lightweight workflow for well-understood changes
argument-hint: "<feature or task description>"
---
Read the workflow definition from the CR3W package root at `chains/scout-and-ticket.chain.md`.

Execute it using the subagent tool with the `chain` parameter. Each `## heading` in the chain file is an agent name. Pass the task description from each step to that agent. Use `{previous}` in the task text so each step receives the prior step's output.

Feature to scout and ticket: $@
