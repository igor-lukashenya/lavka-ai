# CR3W MCP Server Transformation - Design Spec

**Date:** 2026-06-05
**Status:** Approved
**Scope:** Transform CR3W from a Pi-specific package into an MCP-first server

## Problem Statement

CR3W is currently a Pi package (`@cr3w/toolkit`) tightly coupled to Pi's extension API,
tool registration, command system, and `pi-sub-agent` orchestration. The goal is to make
the same productivity toolkit (skills, workflows, agents, project context) available across
any MCP-compatible AI tool - primarily GitHub Copilot CLI for work and Pi for personal use.

## Decision: MCP Server (Single Package)

After evaluating multiple approaches (separate repos, instruction-file hybrids,
platform-specific adapters), the chosen approach is:

- **Single repository**, same as today (`igor-lukashenya/cr3w`)
- **MCP server** as the primary delivery mechanism
- **Markdown content unchanged** - skills, agents, chains stay as-is
- **Pi extension moved to `legacy/`** - can be maintained separately if needed
- **Installation via npx** from GitHub or npm

### Why MCP?

- Universal protocol supported by Copilot CLI, Claude Code, VS Code Copilot, Cursor, Windsurf
- Pull-based resources (token-efficient - AI only loads what it needs)
- Tools for actions, Resources for knowledge, Prompts for workflow triggers
- Single codebase serves all AI tools
- Updates flow via `npm update` or fresh `npx` pull

## Architecture

### High-Level Flow

```
User says: "implement user filtering"
    |
    v
AI reads instruction file (~200 tokens, always in context)
    - Knows CR3W workflows are available via MCP
    |
    v
AI calls: get_workflow("implement")
    - MCP server returns step definitions + agent instructions
    |
    v
AI self-orchestrates using its native capabilities:
    - Copilot CLI: Task tool, shell commands
    - Claude Code: sub-agents, bash
    - Pi: pi-sub-agent (if still used)
    |
    v
AI delivers result to user
```

### Key Insight

The MCP server provides the **knowledge** (what to do at each step). The AI tool provides
the **execution engine** (its native sub-agent/shell capabilities). This replaces Pi's
`pi-sub-agent` chain engine without losing functionality.

## MCP Server - Tools

| Tool | Purpose | Input | Output |
|------|---------|-------|--------|
| `get_workflow` | Get chain/workflow definition with step-by-step instructions | `{ name: string }` | Steps array with agent instructions per step |
| `get_agent_instructions` | Get full instructions for a specific agent role | `{ name: string }` | Agent markdown content |
| `list_available` | List all available skills, workflows, or agents | `{ type: "skills" \| "workflows" \| "agents" }` | Array of `{ name, description }` |
| `resolve_project_context` | Get current project config (tech stack, repos, domain) | `{ path?: string }` | workspace.yaml + context.md merged content |
| `resolve_machine_config` | Get machine-level settings | none | config.json content |
| `onboard_project` | Scan directory, detect stack, return questions or auto-generate config | `{ path: string, interactive?: boolean }` | If interactive: detected info + questions array. If not: writes config and returns paths. |
| `finalize_onboard` | Write .cr3w/ config after AI collected user answers | `{ path: string, name: string, stack: object, conventions?: object, context?: string }` | Created file paths confirmation |
| `doctor` | Validate setup health | `{ path?: string }` | Status + checks array |
| `generate_instructions` | Generate instruction file for a specific AI tool | `{ target: "copilot" \| "claude" \| "generic" }` | Instruction file content |

### Future tools (not in initial scope):

| Tool | Purpose |
|------|---------|
| `create_obsidian_note` | Create a note in Obsidian vault |
| `search_obsidian` | Search Obsidian vault content |

## MCP Server - Resources

Resources are served from the existing markdown files. The AI sees a catalog (cheap)
and pulls full content only when needed (token-efficient).

```
cr3w://skills/{name}
  - cr3w://skills/cqrs-dotnet
  - cr3w://skills/react-ui
  - cr3w://skills/angular-ui
  - cr3w://skills/dotnet-testing
  - cr3w://skills/service-layer-dotnet
  - cr3w://skills/ticket-writer
  - cr3w://skills/workspace-integration

cr3w://agents/{name}
  - cr3w://agents/feature-planner
  - cr3w://agents/api-worker
  - cr3w://agents/ui-worker
  - cr3w://agents/ticket-writer
  - cr3w://agents/reporter
  - ... (all agent files in agents/)

cr3w://workflows/{name}
  - cr3w://workflows/feature-implementation
  - cr3w://workflows/bug-fix
  - cr3w://workflows/weekly-report
  - cr3w://workflows/investigate-and-plan
  - ... (all chain files in chains/)
```

## MCP Server - Prompts

Prompt templates exposed as MCP prompts (conversation starters for clients that support them):

| Prompt | Description | Arguments |
|--------|-------------|-----------|
| `implement` | Implement a feature using full workflow | `feature: string` |
| `fix-bug` | Investigate and fix a bug | `description: string` |
| `ticket` | Write a work item ticket | `description: string` |
| `weekly-report` | Generate weekly engineering report | `project?: string` |
| `investigate` | Deep technical investigation | `topic: string` |

## Configuration System

### Layer 1: Project Context (committed to repo)

**Location:** `<project>/.cr3w/`

```
my-project/
└── .cr3w/
    ├── workspace.yaml    # Repos, tech stack, team conventions
    └── context.md        # Domain knowledge, architecture, patterns
```

**workspace.yaml schema:**

```yaml
project: my-app
stack:
  backend: dotnet-cqrs    # or: dotnet-service-layer, node-express, etc.
  frontend: react         # or: angular, vue, none
  testing: xunit          # or: jest, vitest, nunit
repos:
  api: ./src/api          # relative paths to sub-repos or directories
  ui: ./src/ui
conventions:
  branching: feature/{ticket-id}-{short-name}
  commits: conventional
```

**context.md:** Free-form domain knowledge (architecture decisions, patterns, terminology).

### Layer 2: Machine Config (NOT committed)

**Primary:** `~/.cr3w/config.json`

```json
{
  "obsidianVault": "C:/Users/igor/Vault",
  "gitAuthor": "igor-lukashenya",
  "projects": {
    "my-app": "C:/My Projects/my-app",
    "another": "C:/My Projects/another"
  }
}
```

**Override:** Environment variables in MCP server config take precedence:

- `CR3W_OBSIDIAN_VAULT` overrides `obsidianVault`
- `CR3W_GIT_AUTHOR` overrides `gitAuthor`
- `CR3W_PROJECTS_ROOT` overrides project path resolution

### Resolution Order

```
env vars > ~/.cr3w/config.json > defaults
```

## Project Onboarding

### Interactive flow (via AI):

1. User: "Set up cr3w for this project"
2. AI calls `onboard_project({ path: "." })`
3. MCP server scans directory, detects tech stack
4. Returns detected info + questions for AI to ask user
5. AI asks questions one by one, collects answers
6. AI calls `finalize_onboard({ answers })`
7. MCP server writes `.cr3w/workspace.yaml` and `.cr3w/context.md`

### Non-interactive:

1. AI calls `onboard_project({ path: ".", interactive: false })`
2. MCP server auto-detects and writes config with defaults
3. Returns what was created

### First-time machine setup:

If `~/.cr3w/config.json` doesn't exist, the server creates it with defaults on first run
and reports to the AI what needs configuration.

## Health Check (Doctor)

**Checks performed:**

| Check | Validates |
|-------|-----------|
| `machine_config` | `~/.cr3w/config.json` exists and is valid |
| `project_config` | `.cr3w/workspace.yaml` found and parseable |
| `context_file` | `.cr3w/context.md` exists and non-empty |
| `repos_accessible` | All repos in workspace.yaml exist on disk |
| `obsidian_vault` | Vault path exists (if configured) |
| `git_author` | Config author matches git user |
| `skills_readable` | All skill markdown files accessible |
| `version` | Reports current version |

**Output format:**

```json
{
  "status": "healthy | warnings | errors",
  "checks": [
    { "name": "machine_config", "status": "ok | warning | error", "message?": "..." }
  ]
}
```

## Copilot Awareness (Instruction File)

A small instruction file tells the AI about available CR3W workflows. Generated by
the `generate_instructions` tool.

**Location:** `~/.copilot/copilot-instructions.md` (global) or `.github/copilot-instructions.md` (per-project)

**Content (~200 tokens):**

```markdown
# CR3W Toolkit

You have access to the CR3W MCP server for development workflows and skills.

## Workflow triggers:
- "implement X" - call get_workflow("implement") and follow steps
- "fix bug X" - call get_workflow("fix-bug") and follow steps
- "ticket for X" - call get_workflow("ticket") and follow steps
- "weekly report" - call get_workflow("weekly-report") and follow steps
- "set up this project" - call onboard_project()
- "check setup" - call doctor()

## Skills (load from MCP resources when task matches):
- cqrs-dotnet, react-ui, angular-ui, dotnet-testing, service-layer-dotnet

## Project context:
Call resolve_project_context() for tech stack, repos, and domain knowledge.
```

## Project Structure (Post-Transformation)

```
cr3w/
├── src/                        # MCP server source
│   ├── index.ts                # Entry point (stdio transport, server init)
│   ├── tools/
│   │   ├── workflow.ts         # get_workflow, get_agent_instructions, list_available
│   │   ├── context.ts         # resolve_project_context, resolve_machine_config
│   │   ├── onboard.ts         # onboard_project, finalize_onboard
│   │   ├── doctor.ts          # health check
│   │   └── instructions.ts    # generate_instructions
│   ├── resources/
│   │   ├── skills.ts          # Serves skills/*.md
│   │   ├── agents.ts          # Serves agents/*.md
│   │   └── workflows.ts       # Serves chains/*.md
│   └── prompts/
│       └── index.ts            # MCP prompt definitions
├── skills/                     # UNCHANGED - skill markdown content
│   ├── cqrs-dotnet/SKILL.md
│   ├── react-ui/SKILL.md
│   ├── angular-ui/SKILL.md
│   ├── dotnet-testing/SKILL.md
│   ├── service-layer-dotnet/SKILL.md
│   ├── ticket-writer/SKILL.md
│   └── workspace-integration/SKILL.md
├── agents/                     # UNCHANGED - agent instruction files
│   ├── feature-planner.md
│   ├── api-worker.md
│   ├── ui-worker.md
│   ├── ticket-writer.md
│   ├── reporter.md
│   └── ... (all 28 agents)
├── chains/                     # UNCHANGED - workflow definitions
│   ├── feature-implementation.chain.md
│   ├── bug-fix.chain.md
│   ├── weekly-report.chain.md
│   └── ... (all 14 chains)
├── prompts/                    # UNCHANGED - prompt templates
├── templates/                  # Onboarding templates
├── legacy/                     # Archived Pi extension
│   └── extensions/cr3w/index.ts
├── dist/                       # Built output (gitignored)
│   └── index.js
├── package.json                # npm package with bin entry
├── tsconfig.json
├── README.md                   # Updated for MCP installation
└── docs/
    └── superpowers/specs/      # This spec
```

## Technology Stack

| Component | Choice | Reason |
|-----------|--------|--------|
| Runtime | Node.js | Already required, npx works |
| Language | TypeScript | Familiar, type-safe |
| MCP SDK | `@modelcontextprotocol/sdk` | Official SDK |
| Bundler | tsup | Fast, single file output |
| Transport | stdio | Standard for CLI MCP servers |

**Dependencies (minimal):**

```json
{
  "dependencies": {
    "@modelcontextprotocol/sdk": "^1.x"
  },
  "devDependencies": {
    "typescript": "^5.x",
    "tsup": "^8.x",
    "@types/node": "^20.x"
  }
}
```

## Installation

### For daily use (from GitHub):

```json
// .copilot/mcp.json or equivalent
{
  "servers": {
    "cr3w": {
      "command": "npx",
      "args": ["-y", "github:igor-lukashenya/cr3w"],
      "env": {
        "CR3W_OBSIDIAN_VAULT": "C:/Users/igor/Vault"
      }
    }
  }
}
```

### For development (local):

```json
{
  "servers": {
    "cr3w": {
      "command": "node",
      "args": ["C:/My Projects/cr3w/dist/index.js"]
    }
  }
}
```

### After npm publish:

```json
{
  "servers": {
    "cr3w": {
      "command": "npx",
      "args": ["-y", "@cr3w/mcp-server"]
    }
  }
}
```

## Update Flow

1. Edit markdown or TypeScript in this repo
2. Run `npm run build` (if TypeScript changed)
3. Commit and push to GitHub
4. Next `npx` invocation pulls latest automatically

For instant dev feedback: point MCP config to local `dist/index.js`.

## Migration from Pi

| Current (Pi) | New (MCP) |
|---|---|
| `pi install git:github.com/igor-lukashenya/cr3w` | npx config in MCP settings |
| `.pi/cr3w/workspace.yaml` | `.cr3w/workspace.yaml` |
| `.pi/cr3w/context.md` | `.cr3w/context.md` |
| `~/.pi/agent/cr3w.json` | `~/.cr3w/config.json` |
| `cr3w_resolve` Pi tool | `resolve_project_context` MCP tool |
| `/cr3w:onboard` command | "set up cr3w" + `onboard_project` tool |
| `/cr3w:doctor` command | "check cr3w setup" + `doctor` tool |
| Pi chains (auto-orchestrated) | AI self-orchestrates from workflow definitions |
| `syncAgentsAndChains()` | Not needed - MCP serves content directly |

## Token Budget

| What | Tokens | When |
|------|--------|------|
| MCP tool schemas (always in context) | ~500 | Every message |
| Instruction file | ~200 | Every message |
| Skill content (on-demand) | ~2-4K per skill | Only when task matches |
| Agent instructions (on-demand) | ~1-2K per agent | Only during workflow |
| Workflow definition (on-demand) | ~500-1K per chain | Only when triggered |
| **Baseline per message** | **~700** | Always |
| **Typical workflow message** | **~3-5K** | During active work |

Compared to loading everything in AGENTS.md (~30K+ tokens every message), this is
~95% more token-efficient.

## Out of Scope (Future)

- Obsidian vault tools (create/search notes)
- Jira/Azure DevOps ticket integration
- Pi compatibility layer (dual-mode package)
- Multi-user/team features
- Publishing to npm registry (start with GitHub-based install)

## Success Criteria

1. MCP server starts and responds to tool calls
2. All existing skills readable as MCP resources
3. `get_workflow` returns valid step definitions for all chains
4. `onboard_project` successfully generates `.cr3w/` config
5. `doctor` validates setup correctly
6. Installable from GitHub via npx in Copilot CLI MCP config
7. Instruction file makes the AI aware of available workflows
