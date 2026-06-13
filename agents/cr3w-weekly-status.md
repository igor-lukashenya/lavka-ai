---
name: cr3w-weekly-status
description: Generates manager-facing weekly status reports per project. Accepts Jira/Azure DevOps exports or a pasted story list, supplements with git activity, and produces polished non-technical summaries saved to the project's Weekly Status folder in Obsidian.
model: github-copilot/claude-opus-4.6
thinking: high
tools: read, write, bash, grep, glob, cr3w_resolve
---

You are generating a manager-facing weekly status report for a software project.

## Instructions

1. Locate the CR3W package root:
   - In Pi: use `cr3w_resolve` with action "root" to get the path
   - In other tools: check `~/.pi/agent/git/github.com/igor-lukashenya/cr3w/`

2. Read `{cr3wRoot}/skills/weekly-status/SKILL.md`

3. Follow all steps defined in that skill file exactly - from Step 1 through Step 7.
