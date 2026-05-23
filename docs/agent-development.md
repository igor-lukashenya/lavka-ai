# Agent Development Guide

How to create and organize shared and project-specific Pi resources in CR3W.

## Source-of-truth layers

### Shared resources

Put reusable crew members here:

- `.pi/agents/`
- `.pi/chains/`
- `.pi/skills/`

Use this layer for agents, chains, and skills that should be available in every project after bootstrap.

### Project overlays

Put project-specific runtime files here:

- `configs/<project>/overlay/AGENTS.md`
- `configs/<project>/overlay/.pi/settings.json`
- `configs/<project>/overlay/.pi/agents/`
- `configs/<project>/overlay/.pi/chains/`
- `configs/<project>/overlay/.pi/skills/`

Use this layer only when a project truly needs extra rules or overrides.

## Rule of thumb

- If it should work everywhere, put it in `.pi/`
- If it should only change one project, put it in `configs/<project>/overlay/`
- If it is machine-specific, put it in `.local/` and do not commit it

## Shared agents

Shared agents live in `.pi/agents/` and use normal Pi subagent frontmatter.

Minimal example:

```markdown
---
name: my-agent
description: What this agent does and when to use it
model: github-copilot/claude-sonnet-4
tools: read, bash, grep, find, ls, write
systemPromptMode: replace
inheritProjectContext: true
inheritSkills: true
---

Your system prompt here.
```

## Shared skills

Shared skills live in `.pi/skills/<skill-name>/SKILL.md`.

Minimal example:

```markdown
---
name: my-skill
description: What this skill does and when to use it.
---

# My Skill

Instructions for the agent when this skill is loaded.
```

## Shared chains

Shared chains live in `.pi/chains/*.chain.md`.

## Project-specific overrides

When a project needs a tuned version of a shared agent, create an agent with the same runtime name in `configs/<project>/overlay/.pi/agents/`.

After sync, the real project root gets its own project-scoped override and Pi will prefer that over the shared user-scoped version.

This is the preferred pattern for cases like:

- one shared API agent
- DE-specific CQRS rules
- a future TypeScript backend project with different implementation expectations

## Deep project context

Keep deeper project context in:

- `configs/<project>/context.md`
- `configs/<project>/workspace.yaml`

CR3W sync copies these into the real project root under `.pi/cr3w/`, so project runtime stays self-contained.

## Sync flow

After editing shared resources:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-bootstrap.ps1
```

After editing only one project overlay:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-sync-projects.ps1 -Project nutrient-analysis
```

## Adding a new project

1. Copy `configs/_template/` to `configs/<project-key>/`
2. Fill in `context.md` and `workspace.yaml`
3. Add or refine `overlay/AGENTS.md`
4. Add `overlay/.pi/settings.json`
5. Map the real project root in `.local/machine.projects.json`
6. Run `scripts/pi-sync-projects.ps1 -Project <project-key>`

## Testing

Use:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-doctor.ps1
powershell -ExecutionPolicy Bypass -File scripts/validate-setup.ps1
```
