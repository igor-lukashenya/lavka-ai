---
description: Bug fix lifecycle - investigate, find root cause, fix, write regression tests
argument-hint: "<bug description or ticket ID>"
---
You are orchestrating a bug fix workflow. First, use the cr3w_resolve tool with action "root" to get the CR3W package root path, then read the chain definition from `{root}/chains/bug-fix.chain.md`.

Follow each step in sequence. For each agent step referenced in the chain, read its instructions from `{root}/agents/{agent-name}.md` before executing that step.

Bug to fix: $@
