# Agent Development Guide

How to create, organize, and orchestrate agents in CR3W.

## How CR3W Agents Work

CR3W agents are markdown files with YAML frontmatter. They're consumed by the `pi-sub-agent` package (or Pi's built-in subagent extension) which spawns each agent as an **isolated `pi` subprocess** with its own context window.

This means:
- Each agent gets a fresh context (no pollution from other steps)
- Agents can run in **parallel** (e.g., UI + API simultaneously)
- Each agent can have its own model, tools, and thinking level
- Output from one agent can feed into the next via `{previous}` placeholder

## Agent Definition Format

Agents live in `agents/*.md`:

```markdown
---
name: my-agent
description: What this agent does and when to use it
model: github-copilot/claude-opus-4.6
thinking: high
tools: read, bash, grep, find, ls, edit, write, cr3w_resolve
systemPromptMode: replace
inheritProjectContext: true
inheritSkills: true
output: false
defaultProgress: true
---

Your system prompt goes here. This becomes the agent's instructions
when spawned as a subprocess.
```

### Frontmatter Fields

| Field | Required | Description |
|-------|----------|-------------|
| `name` | Yes | Unique agent identifier (used in chains and subagent calls) |
| `description` | Yes | What the agent does - shown in agent listings |
| `model` | No | Model to use (e.g., `github-copilot/claude-sonnet-4`) |
| `thinking` | No | Thinking level: `off`, `low`, `medium`, `high`, `xhigh` |
| `tools` | No | Comma-separated list of tools to enable |
| `systemPromptMode` | No | `replace` = use only this prompt; omit = append to default |
| `inheritProjectContext` | No | `true` = load project AGENTS.md and context files |
| `inheritSkills` | No | `true` = auto-discover and load matching skills |
| `output` | No | `false` = don't write output to a file automatically |
| `defaultProgress` | No | `true` = show progress indicator by default |

### Model Selection Guidelines

| Agent Role | Recommended Model | Rationale |
|------------|-------------------|-----------|
| Scout/Researcher | Sonnet-class | Fast, good at navigation, cost-effective for many tool calls |
| Planner/Designer | Opus-class + high thinking | Needs deep reasoning for architecture decisions |
| Worker (UI/API) | Opus-class + high thinking | Implementation requires careful, correct code |
| Reviewer/Validator | Sonnet-class | Pattern matching and checklist verification |
| Test Writer | Sonnet-class | Follows patterns, doesn't need deep reasoning |

### Tool Selection Guidelines

| Agent Role | Tools | Rationale |
|------------|-------|-----------|
| Read-only (scout, planner, reviewer) | `read, bash, grep, find, ls` | No write access, exploration only |
| Workers (ui-worker, api-worker) | `read, bash, grep, find, ls, edit, write` | Full file manipulation |
| With CR3W context | Add `cr3w_resolve` | Access to workspace config and project paths |

## Orchestration Modes

### 1. Sequential Chains (via chain files)

Chain files define a sequence of agents where output flows from one to the next. This is the simplest orchestration pattern:

```markdown
## scout
output: research.md
...task description with {task} placeholder...

## planner
reads: research.md
output: plan.md
...task description with {previous} placeholder...

## worker
reads: plan.md
output: implementation.md
...task description with {previous} placeholder...
```

Chain files are consumed by the orchestrating agent (the main Pi session). They describe workflow steps but don't directly spawn subprocesses - that depends on how the prompt template invokes them.

### 2. Parallel Execution (via subagent tool)

The `pi-sub-agent` package registers a `subagent` tool that the LLM can call with three modes:

**Single agent:**
```json
{
  "agent": "scout",
  "task": "Find all authentication code in the API repo"
}
```

**Parallel (UI + API simultaneously):**
```json
{
  "tasks": [
    { "agent": "ui-worker", "task": "Implement the filter component..." },
    { "agent": "api-worker", "task": "Implement the filter endpoint..." }
  ]
}
```

**Chain (sequential with output forwarding):**
```json
{
  "chain": [
    { "agent": "scout", "task": "Find patterns for user filtering" },
    { "agent": "feature-planner", "task": "Create plan based on: {previous}" },
    { "agent": "ui-worker", "task": "Implement UI from plan: {previous}" }
  ]
}
```

### 3. Mixed Sequential + Parallel

The most powerful pattern combines both. A prompt template or chain can:
1. Run scout sequentially (needs to finish before planning)
2. Run planner sequentially (needs scout output)
3. Run UI + API workers in **parallel** (independent, both read the plan)
4. Run validator sequentially (needs both implementations)

This is typically orchestrated by the main agent reading the chain file and deciding which steps can be parallelized.

## Where Agents Live

### Package-level (CR3W shared agents)

```
cr3w/agents/*.md
```

These are distributed with the CR3W package and available to all projects. They're generic, project-agnostic agents.

### User-level (personal agents)

```
~/.pi/agent/agents/*.md
```

Personal agents only on your machine. Not shared.

### Project-level (project-specific agents)

```
<project>/.pi/agents/*.md
```

Project-scoped agents committed to the repo. Override package-level agents with the same name. Use when a project needs a specialized version of a shared agent.

### Resolution Order

When `agentScope: "both"` is used:
1. User-level agents are loaded first
2. Project-level agents override user-level agents with the same `name`

CR3W package agents are loaded via Pi's package system and available as user-scope resources.

## Writing Good Agent Prompts

### Structure

```markdown
---
name: my-agent
description: ...
...frontmatter...
---

[Role statement - who is this agent]

## Setup
[What to read/resolve before starting]

## Process
[Step-by-step workflow]

## Output Format
[Expected output structure]

## Rules
[Constraints and patterns to follow]
```

### Key Principles

1. **Self-contained** - agents may run with no prior context. Include setup steps to read project config.
2. **Deterministic** - give explicit process steps, not vague instructions.
3. **Scoped** - each agent does one thing well. Don't combine scouting + planning + implementation.
4. **Pattern-aware** - instruct agents to find and follow existing patterns in the codebase.
5. **Output-formatted** - specify what the output should look like so downstream agents can parse it.

### Setup Pattern (for project-aware agents)

Most CR3W agents start with this pattern:

```markdown
## Setup - Read These First

1. **Use cr3w_resolve** with action "project" to get current project paths.
2. **Read workspace config** from `.pi/cr3w/workspace.yaml`.
3. **Read project context** from `.pi/cr3w/context.md`.
```

This ensures the agent has project context even in an isolated subprocess.

## Chain File Format

Chain files live in `chains/*.chain.md`:

```markdown
---
name: my-workflow
description: What this workflow does end-to-end
---

## agent-name-1

output: step1-output.md
progress: true

Task description for step 1. Use {task} for the original user input.

## agent-name-2

reads: step1-output.md
output: step2-output.md
progress: true

Task description for step 2. Use {previous} to reference output from step 1.

Original task: {task}
```

### Chain Frontmatter

| Field | Description |
|-------|-------------|
| `output` | Filename for this step's output (used by `reads` in later steps) |
| `reads` | Comma-separated list of previous output files to include |
| `progress` | Show progress indicator for this step |

### Placeholders

| Placeholder | Expands To |
|-------------|------------|
| `{task}` | The original user input/feature description |
| `{previous}` | The output from the immediately preceding step |

## Designing Parallel-Safe Workflows

When agents run in parallel, they must be **independent**:

- They cannot depend on each other's output
- They should work on different files/repos (no merge conflicts)
- They should both have access to the shared plan

**Good parallel split:**
```
scout -> planner -> [ui-worker, api-worker] -> validator
                    ^^^^^^^^^^^^^^^^^^^^^^^^
                    These run in parallel
```

**Bad parallel split:**
```
[scout, planner]  # Planner needs scout output!
```

### Designing for Parallel UI + API

The `feature-planner` agent should produce output with clearly separated tracks:

```markdown
## UI Track
1. Create component X in path Y
2. Add route Z
3. Wire up service calls

## API Track
1. Create command handler A
2. Add endpoint B
3. Update database migration C
```

This lets ui-worker and api-worker each read the plan and work on their track independently.

## Adding a New Agent

1. Create `agents/<name>.md` with proper frontmatter
2. Reference it from a prompt template or chain
3. `/reload` to pick it up (or restart Pi)
4. Test with a direct subagent call: "Use the <name> agent to..."

## Adding a New Chain

1. Create `chains/<name>.chain.md`
2. Create a matching prompt template in `prompts/<name>.md` that references it
3. `/reload` to pick it up
4. Invoke with `/<name> <task>`

## Adding a New Prompt Template

1. Create `prompts/<name>.md` with frontmatter (`description`, optional `argument-hint`)
2. The template body instructs the main agent how to orchestrate the workflow
3. `/reload` to pick it up

## Testing Agents

### Test a single agent in isolation:

```
Use the subagent tool to run "scout" with task: "Find all API endpoints in this project"
```

### Test a chain:

```
/implement Add dark mode toggle to settings page
```

### Verify agent output quality:

- Does the agent find the right files?
- Does it follow existing patterns?
- Is the output structured enough for the next agent to consume?
- Does it respect the tools it was given (no writes for read-only agents)?

## Debugging

### Agent not found

- Check `name` field in frontmatter matches what the chain/prompt references
- Check the file is in the right location (`agents/` under CR3W package root)
- Run `/reload` after changes

### Agent produces poor output

- Add more specific process steps
- Include example output format
- Add constraints ("do NOT modify files", "always read workspace.yaml first")
- Consider a different model (upgrade to Opus for complex reasoning)

### Parallel agents conflict

- Ensure they work on different files/directories
- Split the plan into clearly separated tracks
- Consider making them sequential if they touch shared files

## Reference: CR3W Agent Inventory

| Agent | Role | Model Tier | Tools |
|-------|------|-----------|-------|
| `scout` | Codebase exploration | Sonnet | read-only + bash |
| `feature-researcher` | Deep research with external sources | Opus | read-only + bash |
| `feature-planner` | Implementation planning | Opus | read-only |
| `ui-worker` | Frontend implementation | Opus | full |
| `api-worker` | Backend implementation | Opus | full |
| `ui-test-writer` | Frontend test writing | Sonnet | full |
| `api-test-writer` | Backend test writing | Sonnet | full |
| `feature-validator` | Final verification | Sonnet | read-only + bash |
| `bug-investigator` | Bug root cause analysis | Opus | read-only + bash |
| `bug-fixer` | Bug fix implementation | Opus | full |
| `bug-planner` | Bug fix planning | Opus | read-only |
| `designer` | Feature design docs | Opus | read-only |
| `ticket-writer` | Standalone ticket creation (all-in-one) | Sonnet | full |
| `ticket-generator` | Structure findings into tickets (no tools) | GPT-4o | none |
| `ticket-saver` | Save ticket files to knowledge base | GPT-4o | write + cr3w_resolve |
| `reviewer` | Code review | Sonnet | read-only + bash |
| `reporter` | Weekly/status reports | Sonnet | read-only + bash |
| `clarifier` | Requirements interview | Sonnet | none |

## Cost Optimization Patterns

Not every agent needs an expensive model. The key principle: **separate concerns by intelligence required**.

### Three-Tier Agent Pattern

Split work into agents by what they actually need:

| Tier | Purpose | Model | Tools | Example |
|------|---------|-------|-------|---------|
| **Explorer** | Navigate code, find patterns | Sonnet | read, bash, grep, find, ls | `scout` |
| **Generator** | Apply rules, structure content | GPT-4o / Haiku | **none** (pure text) | `ticket-generator` |
| **Saver** | Resolve paths, write files | GPT-4o / Haiku | read, ls, write, cr3w_resolve | `ticket-saver` |

The key insight: the **generator step needs NO tools**. It's pure text-in, text-out. That's the cheapest possible agent call.

**Example - Ticket workflow in chains:**

```
scout (Sonnet, tools)  ->  ticket-generator (GPT-4o, no tools)  ->  ticket-saver (GPT-4o, write only)
       |                          |                                       |
   Expensive:                 Cheapest:                              Cheapest:
   reads code,             pure text generation,                  read config,
   traces patterns,        applies templates/rules,              find next number,
   finds files             writes acceptance criteria            write file
```

**For standalone use** (`/ticket` command), the all-in-one `ticket-writer` agent handles everything in a single step - it explores, generates, and saves. This avoids subprocess overhead for simple one-off tickets.

### When to Use Expensive Models

| Task Type | Model | Why |
|-----------|-------|-----|
| Code exploration, file navigation | Sonnet | Many tool calls, breadth over depth |
| Architecture decisions, planning | Opus + thinking | Needs deep reasoning about tradeoffs |
| Code implementation | Opus + thinking | Must produce correct, complete code |
| Template filling, formatting | GPT-4o / Haiku | Purely mechanical structuring |
| File I/O, config resolution | GPT-4o / Haiku | Mechanical, no reasoning needed |
| Validation, checklist verification | Sonnet | Pattern matching, not reasoning |

### The "No Tools" Pattern

When an agent only needs to transform text (apply templates, restructure, summarize), give it **no tools**:

```yaml
tools: 
```

This means:
- Zero tool call overhead (no system prompt bloat from tool descriptions)
- Fastest possible response (single LLM call, no loops)
- Cheapest model can be used (pure text generation)
- Can't accidentally re-explore or modify files

Use this for: ticket-generator, summary writers, format converters, report structurers.

### Agent Roles in CR3W Chains

| Agent | Role in Chain | Tools | Model |
|-------|---------------|-------|-------|
| `scout` | Explore code | read, bash, grep, find, ls | Sonnet |
| `ticket-generator` | Structure findings into tickets | none | GPT-4o |
| `ticket-saver` | Write ticket files to KB | read, ls, write, cr3w_resolve | GPT-4o |
| `ticket-writer` | All-in-one for standalone `/ticket` | full | Sonnet |
| `feature-planner` | Create implementation plan | read, grep, find, ls | Opus |
| `feature-researcher` | Deep research | read, bash, grep, find, ls | Opus |
| `reporter` | Generate reports | read, bash, ls | Sonnet |
