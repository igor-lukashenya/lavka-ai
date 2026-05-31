---
description: Bug fix lifecycle - investigate, find root cause, fix, write regression tests
argument-hint: "<bug description or ticket ID>"
---
You are orchestrating a bug fix workflow. Read the chain definition from the CR3W package root (provided in the system prompt) at path `chains/bug-fix.chain.md`.

Follow each step in sequence. For each agent step referenced in the chain, read its instructions from `agents/{agent-name}.md` in the CR3W package root.

Bug to fix: $@
