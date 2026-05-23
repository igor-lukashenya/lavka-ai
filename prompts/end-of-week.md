---
description: End-of-week - generate weekly status reports and personal synthesis
argument-hint: "[project names or 'all']"
---
You are orchestrating an end-of-week workflow. First, use the cr3w_resolve tool with action "root" to get the CR3W package root path, then read the chain definition from `{root}/chains/end-of-week.chain.md`.

Follow each step in sequence. For each agent step referenced in the chain, read its instructions from `{root}/agents/{agent-name}.md` before executing that step.

Projects: $@
