---
description: Scout codebase and write a ticket - lightweight workflow for well-understood changes
argument-hint: "<feature or task description>"
---
Use the subagent tool with the chain parameter to execute this workflow:

1. First, use the "scout" agent to research and find all relevant code, patterns, and files for: $@
2. Then, use the "ticket-generator" agent to structure the scout findings into a well-formatted ticket. Pass the scout output via {previous}.
3. Finally, use the "ticket-saver" agent to save the generated ticket to the knowledge base. Pass the ticket content via {previous}.

Execute this as a chain so each step receives the previous step's output.
