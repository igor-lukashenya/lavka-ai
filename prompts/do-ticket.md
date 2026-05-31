---
description: Implement a Jira ticket - read existing design, plan, implement, test, validate
argument-hint: "<ticket ID or title>"
---
You are orchestrating a ticket implementation workflow. Read the chain definition from the CR3W package root (provided in the system prompt) at path `chains/ticket-implementation.chain.md`.

Follow each step in sequence. For each agent step referenced in the chain, read its instructions from `agents/{agent-name}.md` in the CR3W package root.

Ticket to implement: $@
