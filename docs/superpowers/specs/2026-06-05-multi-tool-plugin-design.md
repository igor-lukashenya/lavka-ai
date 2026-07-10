# CR3W Multi-Tool Plugin Design

Date: 2026-06-05
Status: Draft

## Problem Statement

CR3W is a shared development toolkit with domain-specific skills (cqrs-dotnet,
react-ui, etc.), agents, and workflows. Currently delivered as an MCP server,
but:

1. Pi.dev blocks custom MCP servers (corporate policy)
2. MCP adds runtime complexity for what is essentially "read markdown files"
3. Both Copilot CLI and Pi.dev have native plugin systems that read skills
   directly from the filesystem

## Decision

Replace the MCP server approach with a multi-tool plugin repo. One source of
truth, multiple tool-specific manifests. Each tool installs natively and reads
skills/agents from the same files.

## Architecture

### Delivery Mechanism

```
cr3w/ (GitHub repo)
  |
  |-- Copilot CLI installs via plugin marketplace
  |     -> ~/.copilot/installed-plugins/cr3w-marketplace/cr3w/
  |     -> Skills auto-discovered, agents installed via CLI
  |
  |-- Pi.dev installs via package system
  |     -> ~/.pi/agent/git/github.com/igor-lukashenya/cr3w/
  |     -> Skills, agents, prompts, chains all auto-discovered
  |
  |-- Claude Code installs via plugin marketplace (same as Copilot)
  |     -> Skills auto-discovered
  |
  |-- Codex/Cursor install via their plugin systems
        -> Same .claude-plugin/plugin.json works
```

### Repo Structure

```
cr3w/
├── skills/                          # Shared across ALL tools
│   ├── cqrs-dotnet/SKILL.md         # .NET CQRS patterns
│   ├── service-layer-dotnet/SKILL.md # .NET service layer
│   ├── react-ui/SKILL.md            # React patterns
│   ├── angular-ui/SKILL.md          # Angular patterns
│   ├── dotnet-testing/SKILL.md      # xUnit, NSubstitute
│   ├── ticket-writer/SKILL.md       # Work item writing
│   ├── workspace-integration/SKILL.md # Workspace config
│   ├── na-search-index/SKILL.md     # Domain-specific
│   └── using-cr3w/SKILL.md          # Bootstrap skill (NEW)
├── agents/                          # Agent definitions (Pi format)
│   ├── cr3w-reporter.md
│   ├── cr3w-weekly-status.md
│   └── ... (31 agents)
├── chains/                          # Multi-step workflows
│   ├── feature-implementation.chain.md
│   ├── bug-fix.chain.md
│   └── ... (14 chains)
├── prompts/                         # Pi prompt templates
│   ├── scout.md
│   ├── implement.md
│   └── ... (19 prompts)
│
├── .claude-plugin/                  # Plugin manifest (Copilot/Claude/Codex/Cursor)
│   ├── plugin.json                  # Plugin metadata
│   └── marketplace.json             # Self-hosted marketplace catalog
├── .codex-plugin/                   # Codex-specific manifest
│   └── plugin.json
├── .cursor-plugin/                  # Cursor-specific manifest
│   └── plugin.json
├── hooks/                           # Lifecycle hooks
│   ├── hooks.json                   # Hook definitions
│   └── session-start                # Bootstrap script
├── templates/                       # Project scaffolding templates
│   ├── AGENTS.md
│   ├── context.md
│   └── workspace.yaml
│
├── src/                             # CLI utilities (optional install)
│   ├── cli.ts                       # Entry point
│   └── lib/
│       └── transform.ts             # Agent format transformation
├── dist/                            # Built CLI (gitignored)
│
├── package.json                     # Dual-purpose: Pi package + npm CLI
├── tsconfig.json
├── tsup.config.ts
├── AGENTS.md                        # Project-level instructions
├── README.md                        # Documentation
└── docs/                            # Internal docs
```

## Key Components

### 1. Bootstrap Skill: `skills/using-cr3w/SKILL.md`

The entry point that tells the AI what CR3W offers and when to use each skill.
Loaded automatically on session start via hooks (Copilot) or extension (Pi).

```markdown
---
name: using-cr3w
description: Bootstrap CR3W toolkit - establishes available skills and when to use them
---

# Using CR3W

## Available Domain Skills

Load these based on your current task:

| Skill | Load When |
|-------|-----------|
| cqrs-dotnet | Implementing .NET backend with CQRS pattern |
| service-layer-dotnet | Implementing .NET backend with service layer |
| react-ui | Building React components or pages |
| angular-ui | Building Angular components or pages |
| dotnet-testing | Writing xUnit tests with NSubstitute |
| ticket-writer | Creating work items (stories, bugs, tasks) |

## Project Context

If the project has a `.cr3w/` folder:
- Read `.cr3w/context.md` for architecture and domain knowledge
- Read `.cr3w/workspace.yaml` for repo structure and tech stack

## Available Agents (Copilot CLI)

Installed agents are available at `~/.copilot/agents/`:
- reporter - weekly engineering reports
- weekly-status - manager-facing status reports
- scout - codebase exploration
- (invoke with /agent or natural language)
```

### 2. Plugin Manifest: `.claude-plugin/plugin.json`

```json
{
  "name": "cr3w",
  "description": "Domain-specific development toolkit: CQRS, React, Angular, .NET testing patterns and project workflows",
  "version": "2.1.0",
  "author": {
    "name": "Igor Lukashenya"
  },
  "homepage": "https://github.com/igor-lukashenya/cr3w",
  "repository": "https://github.com/igor-lukashenya/cr3w",
  "license": "MIT",
  "keywords": [
    "cqrs",
    "dotnet",
    "react",
    "angular",
    "testing",
    "domain-skills"
  ]
}
```

### 3. Marketplace Manifest: `.claude-plugin/marketplace.json`

Self-hosted marketplace so other devs can install:

```json
{
  "name": "cr3w-marketplace",
  "owner": {
    "name": "Igor Lukashenya"
  },
  "metadata": {
    "description": "CR3W development toolkit plugins",
    "version": "1.0.0"
  },
  "plugins": [
    {
      "name": "cr3w",
      "source": {
        "source": "url",
        "url": "https://github.com/igor-lukashenya/cr3w.git"
      },
      "description": "Domain-specific development toolkit for .NET CQRS, React, Angular, and testing patterns",
      "version": "2.1.0",
      "strict": true
    }
  ]
}
```

### 4. Session-Start Hook: `hooks/hooks.json`

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|clear|compact",
        "hooks": [
          {
            "type": "skill",
            "skill": "using-cr3w"
          }
        ]
      }
    ]
  }
}
```

### 5. CLI Utility (kept but optional)

The CLI remains for operations that benefit from code:

```bash
# Install agents to Copilot CLI (transforms Pi format)
npx @cr3w/mcp-server install-agents --target copilot

# Validate project setup
npx @cr3w/mcp-server doctor

# Initialize project config
npx @cr3w/mcp-server init
```

This is NOT required for the plugin to work. It is a convenience tool for
agent installation and project setup.

### 6. Package.json (dual-purpose)

```json
{
  "name": "@cr3w/toolkit",
  "version": "2.1.0",
  "description": "CR3W development toolkit - domain skills for AI coding tools",
  "type": "module",
  "bin": {
    "cr3w": "./dist/cli.js"
  },
  "main": "./dist/cli.js",
  "scripts": {
    "build": "tsup",
    "lint": "markdownlint-cli2 ..."
  },
  "files": [
    "dist",
    "skills",
    "agents",
    "chains",
    "prompts",
    "templates",
    "hooks",
    ".claude-plugin"
  ]
}
```

## Installation Flow

### Copilot CLI

```bash
# One-time: register marketplace
copilot plugin marketplace add igor-lukashenya/cr3w

# Install
copilot plugin install cr3w@cr3w

# Optional: install agents for agent picker
npx @cr3w/toolkit install-agents --target copilot
```

After install, skills auto-load. The `using-cr3w` skill bootstraps at session
start, telling the AI what domain skills are available.

### Pi.dev

Already works. Pi discovers the package from the git-based install. Skills,
agents, prompts, and chains are all auto-discovered from the folder structure.

### Claude Code

```bash
# Same marketplace works
/plugin marketplace add igor-lukashenya/cr3w
/plugin install cr3w@cr3w
```

### Codex CLI

```bash
/plugins
# Search for cr3w, select install
```

## Update Flow

1. Developer pushes changes to GitHub (e.g., updates `skills/cqrs-dotnet/SKILL.md`)
2. Each tool updates on next session:
   - Copilot CLI: `copilot plugin update cr3w` (or auto on session start)
   - Pi.dev: auto-pulls on session start
   - Claude Code: `/plugin update cr3w`

## What Gets Removed

- `src/index.ts` (MCP server entry point)
- `src/tools/workflow.ts` (MCP tool - replaced by skills)
- `src/tools/context.ts` (MCP tool - replaced by using-cr3w skill)
- `src/tools/onboard.ts` (MCP tool - replaced by CLI init command)
- `src/tools/doctor.ts` (MCP tool - kept as CLI command)
- `src/tools/instructions.ts` (MCP tool - no longer needed)
- `src/resources/` (MCP resources - tools read files directly)
- `src/prompts/` (MCP prompts - tools use skills instead)
- `@modelcontextprotocol/sdk` dependency
- `zod` dependency
- `mcp-config.json` reference in docs

## What Gets Added

- `.claude-plugin/plugin.json` (~500 bytes)
- `.claude-plugin/marketplace.json` (~400 bytes)
- `.codex-plugin/plugin.json` (~500 bytes)
- `.cursor-plugin/plugin.json` (~500 bytes)
- `hooks/hooks.json` (~200 bytes)
- `hooks/session-start` (script that loads bootstrap)
- `skills/using-cr3w/SKILL.md` (bootstrap skill, ~2KB)

## What Stays

- `skills/` (all 8 domain skills, unchanged)
- `agents/` (all 31 agents, unchanged)
- `chains/` (all 14 workflows, unchanged)
- `prompts/` (all 19 prompt templates, unchanged)
- `templates/` (project scaffolding, unchanged)
- `src/cli.ts` (CLI entry point, simplified)
- `src/lib/transform.ts` (agent format transformation)
- `src/tools/agents.ts` (install_agents logic)
- `package.json` (updated for dual-purpose)
- `AGENTS.md` (project instructions)
- `README.md` (updated)

## Per-Project Setup

When using CR3W in a project (e.g., Nutrient Analysis):

```
nutrient-analysis/
├── .cr3w/                    # CR3W project config
│   ├── context.md            # Architecture, domain knowledge
│   └── workspace.yaml        # Repos, tech stack, team
├── AGENTS.md                 # Optional: project-specific instructions
└── ... (project files)
```

Both Pi.dev and Copilot CLI read `.cr3w/` when the `using-cr3w` skill tells
them to. No per-tool duplication needed in the project.

## Migration Steps

1. Add plugin manifests (.claude-plugin/, .codex-plugin/, .cursor-plugin/)
2. Add hooks/ folder with session-start
3. Create `skills/using-cr3w/SKILL.md` bootstrap skill
4. Remove MCP-specific code (src/index.ts, src/tools/workflow|context|onboard|instructions, src/resources/, src/prompts/)
5. Remove MCP dependencies (SDK, zod)
6. Update package.json (rename, simplify deps)
7. Update README.md with new installation instructions
8. Keep src/cli.ts with install-agents and doctor commands
9. Update tsup.config.ts (single entry point: src/cli.ts)

## Design Note: Marketplace Location

For Superpowers, the marketplace is a SEPARATE repo (`superpowers-marketplace`)
from the plugin itself (`superpowers`). This lets one marketplace list multiple
plugins from different repos.

For CR3W, we self-host the marketplace in the same repo. This is simpler for a
private/org toolkit. If we later add more plugins (e.g., a separate
analytics-skills repo), we can extract the marketplace to its own repo then.

The Copilot CLI install command becomes:

```bash
copilot plugin marketplace add igor-lukashenya/cr3w
copilot plugin install cr3w@cr3w
```

## Open Questions

None. Design is complete.

## Addendum (2026-07-11): GitHub-native install for every tool

Requirement clarified: users must install CR3W **directly from the GitHub repo,
without cloning**, in every supported tool — modeled on how
[obra/superpowers](https://github.com/obra/superpowers) ships one repo to many
tools. Skill content is unchanged (all tools implement the Agent Skills open
standard, `SKILL.md` with `name` + `description`); only the per-tool manifests
matter. Each tool's plugin/marketplace installer fetches the repo and reads the
single repo-root `skills/` folder.

| Tool | Manifest in repo | User install |
|------|------------------|--------------|
| Claude Code | `.claude-plugin/marketplace.json` (`source: "./"`) + `plugin.json` | `/plugin marketplace add igor-lukashenya/cr3w` → `/plugin install cr3w@cr3w` |
| Copilot CLI | same `.claude-plugin/` | `copilot plugin marketplace add igor-lukashenya/cr3w` → `copilot plugin install cr3w@cr3w` |
| Codex | `.agents/plugins/marketplace.json` + `.codex-plugin/plugin.json` (`skills: ./skills/`) | `codex plugin marketplace add igor-lukashenya/cr3w` → `codex plugin install cr3w` |
| Cursor | `.cursor-plugin/marketplace.json` + `.cursor-plugin/plugin.json` (`skills: ./skills/`) | `/add-plugin`, or Team Marketplace → import repo URL |
| opencode | `.opencode/plugins/cr3w.js` + `package.json` `main` | add `"@cr3w/toolkit@git+https://github.com/igor-lukashenya/cr3w.git"` to `opencode.json` `plugin` |
| Pi.dev | `package.json` `pi.skills` | `pi install git:github.com/igor-lukashenya/cr3w` |

Corrections to earlier notes: `.cursor-plugin/` **is** a real Cursor format
(Cursor plugin spec: `cursor/plugins`, `cursor.com/docs/plugins`) and stays; the
opencode plugin registers `skills/` via a `config` hook (no symlinks). The
discarded interim idea of a `cr3w install-skills` CLI required a clone and was
dropped.
