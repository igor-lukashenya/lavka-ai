---
description: Implement a Jira ticket - read existing design, plan, implement, test, validate
argument-hint: "<ticket ID or title>"
---
You are orchestrating a ticket implementation workflow. First, use the cr3w_resolve tool with action "root" to get the CR3W package root path, then read the chain definition from `{root}/chains/ticket-implementation.chain.md`.

Follow each step in sequence. For each agent step referenced in the chain, read its instructions from `{root}/agents/{agent-name}.md` before executing that step.

Ticket to implement: $@
