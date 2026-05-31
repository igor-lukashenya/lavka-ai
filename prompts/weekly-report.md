---
description: Weekly engineering report - scan git logs across repos, produce markdown report
argument-hint: "<customer or project> [week]"
---
You are orchestrating a weekly report workflow. Read the chain definition from the CR3W package root (provided in the system prompt) at path `chains/weekly-report.chain.md`.

Follow each step in sequence. For each agent step referenced in the chain, read its instructions from `agents/{agent-name}.md` in the CR3W package root.

Generate weekly report for: $@
