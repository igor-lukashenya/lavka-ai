---
description: Weekly engineering report - scan git logs across repos, produce markdown report
argument-hint: "<customer or project> [week]"
---
You are orchestrating a weekly report workflow. First, use the cr3w_resolve tool with action "root" to get the CR3W package root path, then read the chain definition from `{root}/chains/weekly-report.chain.md`.

Follow each step in sequence. For each agent step referenced in the chain, read its instructions from `{root}/agents/{agent-name}.md` before executing that step.

Generate weekly report for: $@
