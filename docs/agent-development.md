# Agent Development Guide

How to create new agents, skills, chains, and project-specific skills for CR3W.

## Agent Files

Agents live in `.pi/agents/` and are markdown files with YAML frontmatter.

### Minimal Agent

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

Your system prompt here. This is what the agent sees as instructions.
```

### Key Frontmatter Fields

| Field | Required | Description |
|-------|----------|-------------|
| `name` | Yes | Agent name (used in `/run name`) |
| `description` | Yes | What the agent does — shown in agent list |
| `model` | Yes | Model to use (e.g., `github-copilot/claude-sonnet-4`) |
| `tools` | Yes | Comma-separated tool list |
| `systemPromptMode` | No | `replace` (full custom) or `append` (add to default) |
| `inheritProjectContext` | No | Load project context files (default: true) |
| `inheritSkills` | No | Load project skills (default: false) |
| `thinking` | No | Thinking level: `low`, `medium`, `high`, `xhigh` |
| `output` | No | Default output file path (e.g., `report.md`) |
| `defaultProgress` | No | Enable progress tracking (default: false) |
| `defaultReads` | No | Files to read before starting |

### Workspace Integration Pattern

All CR3W agents should start by resolving the workspace config. Include this in your system prompt:

```markdown
## Setup — Read These First

1. **Get resolved settings**:
   ```bash
   powershell -ExecutionPolicy Bypass -File "scripts/resolve-config.ps1" -Project {project} -Format json
   ```

2. **Read workspace config**: `configs/{project}/workspace.yaml`
3. **Read project context**: `configs/{project}/context.md`
```

This ensures the agent knows the repo paths, tech stacks, and output destinations for the project.

## Skill Files

Skills live in `.pi/skills/{skill-name}/SKILL.md` and follow the [Agent Skills standard](https://agentskills.io/specification).

### Minimal Skill

```markdown
---
name: my-skill
description: What this skill does and when to use it. Be specific about triggers.
---

# My Skill

Instructions for the agent when this skill is loaded.
```

### Skill Name Rules

- Lowercase letters, numbers, hyphens only
- No leading/trailing hyphens, no consecutive hyphens
- Must match the parent directory name
- Max 64 characters

### When to Use Skills vs Agents

| Use a **skill** when... | Use an **agent** when... |
|-------------------------|-------------------------|
| Instructions apply to any agent | The task needs a specialized system prompt |
| It's a capability add-on (e.g., workspace resolution) | It runs as a standalone workflow step |
| It should load on-demand based on task matching | It's invoked explicitly with `/run` |

## Chain Files

Chains live in `.pi/agents/{name}.chain.md` and define multi-step agent pipelines.

### Chain Format

```markdown
---
name: my-chain
description: What this chain does
---

## agent-one
output: step1-output.md

Task for the first agent. Use {task} for the user's original input.

## agent-two
reads: step1-output.md
progress: true

Task for the second agent. Use {previous} for the first agent's output.
```

### Chain Variables

| Variable | Description |
|----------|-------------|
| `{task}` | Original user input from the first step |
| `{previous}` | Output from the previous step |
| `{chain_dir}` | Shared directory for chain artifacts |

### Per-Step Config

Config lines go immediately after the `## agent-name` header, before a blank line:

```markdown
## investigator
output: investigation.md
model: github-copilot/claude-sonnet-4
progress: true
reads: context.md

The task text starts after a blank line.
```

Available step configs: `output`, `reads`, `model`, `skills`, `progress`.

## Customer-Specific Skills

For skills that only apply to one project (like `na-story-writer` for Cargill's Nutrient Analysis):

1. Create the skill in `.pi/skills/{customer}-{feature}/SKILL.md`
2. Reference the project's workspace config in the skill instructions
3. Include project-specific patterns, Jira keys, and conventions

### Example: Customer-specific Jira writer

```markdown
---
name: bms-story-writer
description: Creates Jira stories for the Brewery Management System (Angry Armada). Use when writing tickets for BMS.
---

# BMS Story Writer

## Context Loading

1. Run: `scripts/resolve-config.ps1 -Project brewery-management -Format json`
2. Read: `configs/angry-armada/workspace.yaml`
3. Read: `configs/angry-armada/context.md`

## Template
[Customer-specific template with their Jira key, patterns, etc.]
```

## Templates

Prompt templates live in `templates/` and are the single source of truth for output formats. Both agents and external tools (Claude Code, Copilot CLI) can reference them.

When creating a new agent, check if a matching template exists in `templates/`. If not, create one alongside the agent.

### Template Naming Convention

| Template | File |
|----------|------|
| Feature investigation | `templates/feature-investigation.md` |
| Architecture design | `templates/architecture-design.md` |
| Jira story | `templates/jira-story.md` |
| Jira bug | `templates/jira-bug.md` |
| Weekly report | `templates/weekly-report.md` |
| Daily log | `templates/daily-log.md` |
| Weekly status (manager) | `templates/weekly-status.md` |
| Weekly synthesis (personal) | `templates/weekly-synthesis.md` |
| Release notes | `templates/release-notes.md` |
| Review checklist | `templates/review-checklist.md` |
| Readiness report | `templates/readiness-report.md` |

## Testing Your Agent

1. **List agents** to verify discovery:
   ```
   /agents
   ```

2. **Run with a simple task**:
   ```
   /run my-agent "Simple test task for project: nutrient-analysis"
   ```

3. **Check workspace resolution** works:
   ```
   /run workspace-resolver "Resolve workspace for nutrient-analysis"
   ```

4. **Run validation**:
   ```bash
   powershell -ExecutionPolicy Bypass -File scripts/validate-setup.ps1
   ```

## Checklist for New Agents

- [ ] Created `.pi/agents/{name}.md` with proper frontmatter
- [ ] Description is specific enough for agent list
- [ ] System prompt includes workspace resolution instructions
- [ ] Model is set to an available provider model
- [ ] Output format is documented in the prompt
- [ ] Matching template exists in `templates/` (if applicable)
- [ ] Agent shows up in `/agents`
- [ ] Tested with at least one project
