# CR3W - Pi Development Toolkit

CR3W (crew) is a [Pi](https://pi.dev) package that provides shared skills, prompts, agents, and workflows for software development teams. Install it once and get a complete toolkit for feature implementation, bug fixing, code review, reporting, and project management across .NET, React, and Angular projects.

## Quick Start

```bash
# Install CR3W
pi install git:github.com/igor-lukashenya/cr3w

# Install required companion packages
pi install npm:pi-sub-agent
pi install npm:pi-skillful
pi install npm:@eko24ive/pi-ask
```

Then in any project:

```bash
cd /path/to/my-project
pi
/cr3w:onboard
```

## Required Packages

CR3W works standalone for basic skills and prompts, but the full workflow experience requires these companion packages:

| Package | Purpose | Install |
|---------|---------|---------|
| **[pi-sub-agent](https://www.npmjs.com/package/pi-sub-agent)** | Multi-agent delegation - runs scout, planner, worker, reviewer as subprocesses. Powers chain workflows like `/implement` and `/fix-bug`. | `pi install npm:pi-sub-agent` |
| **[pi-skillful](https://www.npmjs.com/package/pi-skillful)** | Inline skill invocation anywhere in prompts (e.g. `/skill:cqrs-dotnet` mid-sentence). Skill visibility toggles. | `pi install npm:pi-skillful` |
| **[@eko24ive/pi-ask](https://www.npmjs.com/package/@eko24ive/pi-ask)** | Interactive `ask_user` clarification tool - lets agents ask structured questions during onboarding and planning. | `pi install npm:@eko24ive/pi-ask` |

### Recommended Extensions

These are optional but improve the CR3W experience:

| Extension | Purpose | Location |
|-----------|---------|----------|
| `dotnet-tools.ts` | Registers `dotnet_check` tool for build/test from the LLM | `~/.pi/agent/extensions/` |
| `git-checkpoint.ts` | Creates git stash checkpoints before each agent turn | `~/.pi/agent/extensions/` |
| `build-guard.ts` | Auto-checks builds after file edits | `~/.pi/agent/extensions/` |
| `session-auto-name.ts` | Names sessions from first user message | `~/.pi/agent/extensions/` |
| `project-context-status.ts` | Shows project name in footer | `~/.pi/agent/extensions/` |

### Recommended Settings

Add to `~/.pi/agent/settings.json` for optimal chain/subagent behavior:

```json
{
  "defaultProvider": "github-copilot",
  "defaultModel": "claude-opus-4.6",
  "defaultThinkingLevel": "high",
  "subagents": {
    "agentOverrides": {
      "worker": {
        "model": "github-copilot/claude-sonnet-4",
        "fallbackModels": ["github-copilot/gpt-4o"]
      },
      "scout": {
        "model": "github-copilot/claude-sonnet-4",
        "fallbackModels": ["github-copilot/gpt-4o"]
      },
      "reviewer": {
        "model": "github-copilot/claude-sonnet-4",
        "fallbackModels": ["github-copilot/gpt-4o"]
      },
      "planner": {
        "model": "github-copilot/claude-sonnet-4",
        "fallbackModels": ["github-copilot/gpt-4o"]
      },
      "researcher": {
        "model": "github-copilot/claude-sonnet-4",
        "fallbackModels": ["github-copilot/gpt-4o"]
      }
    }
  }
}
```

## Setting Up a New Project

### Interactive (recommended)

```bash
cd /path/to/my-project
pi
/cr3w:onboard
```

This scans the directory, asks questions, and generates:

- `.pi/cr3w/workspace.yaml` - project repos, tech stack, destinations
- `.pi/cr3w/context.md` - domain context for agents
- `AGENTS.md` - project-level instructions for Pi
- `.pi/settings.json` - Pi session config
- `~/.pi/agent/cr3w.json` - machine-level project registry (created on first use)

### Quick Init (no questions)

```bash
/cr3w:init [project-name]
```

Auto-detects everything and generates config with sensible defaults.

### Health Check

```bash
/cr3w:doctor
```

Validates config, paths, and repo availability.

## Available Commands

### Extension Commands (from CR3W extension)

| Command | Description |
|---------|-------------|
| `/cr3w:onboard` | Interactive project setup wizard |
| `/cr3w:init` | Quick init with auto-detected defaults |
| `/cr3w:doctor` | Validate CR3W setup and health |
| `/cr3w:report` | Generate weekly report |

### Single-Step Workflows (prompt templates)

| Command | Description |
|---------|-------------|
| `/research <feature>` | Research a feature - explore codebase, find patterns |
| `/plan <feature>` | Plan implementation with detailed steps |
| `/investigate <topic>` | Deep technical investigation |
| `/bug <description>` | Investigate a bug - trace root cause |
| `/ticket <feature>` | Write a Jira story or ticket |
| `/review [branch]` | Generate code review checklist |
| `/scan [path]` | Scan project structure and detect tech stack |
| `/onboard <path>` | Onboard a new project (prompt-based) |
| `/standup [project]` | Daily standup log from git activity |
| `/release <refs>` | Release notes from git tags |

### Multi-Step Workflows (chain prompts)

These orchestrate multiple agents in sequence. With `pi-sub-agent` installed, chains can delegate to specialized sub-processes:

| Command | Description | Chain |
|---------|-------------|-------|
| `/implement <feature>` | Full feature lifecycle | research -> plan -> implement UI + API -> test -> validate |
| `/implement-api <feature>` | API-only feature | research -> plan -> backend -> test -> validate |
| `/fix-bug <bug>` | Bug fix lifecycle | investigate -> root cause -> fix -> regression test |
| `/full-feature <feature>` | Discovery to delivery | investigate -> design -> implement -> test |
| `/investigate-and-plan <feature>` | Research to tickets | research -> findings -> design -> Jira tickets |
| `/design <feature>` | Design phase | create design from research -> generate tickets |
| `/do-ticket <ticket>` | Implement a ticket | read design -> plan -> implement -> test -> validate |
| `/pre-release <project> <refs>` | Release readiness | review -> audit -> release notes -> readiness |
| `/weekly-report <project>` | Engineering report | resolve workspace -> scan git logs -> generate report |
| `/end-of-week [projects]` | Weekly synthesis | status reports -> personal synthesis |

## Available Skills

Skills load automatically when the task matches, or invoke explicitly with `/skill:name`:

| Skill | Use When |
|-------|----------|
| `cqrs-dotnet` | Implementing backend features in .NET CQRS projects (CDS-CQRS, CDS-URF) |
| `service-layer-dotnet` | Implementing backend features in traditional service/repository .NET projects |
| `react-ui` | Implementing React frontend features with TypeScript |
| `angular-ui` | Implementing Angular frontend features with TypeScript |
| `dotnet-testing` | Writing .NET tests with xUnit, NSubstitute/Moq |
| `workspace-integration` | Understanding project structure, resolving paths and destinations |
| `ticket-writer` | Creating work item tickets (stories, bugs, tasks) for any project |

## Architecture

### How It Works

```
┌─────────────────────────────────────────────────────────────┐
│  You type: /implement Add user filtering to admin page      │
└─────────────────────────────────────────┬───────────────────┘
                                          │
                                          ▼
┌─────────────────────────────────────────────────────────────┐
│  Prompt template (prompts/implement.md) expands             │
│  -> Uses cr3w_resolve tool to find package root             │
│  -> Reads chain definition from chains/                     │
│  -> Reads agent instructions from agents/                   │
└─────────────────────────────────────────┬───────────────────┘
                                          │
                                          ▼
┌─────────────────────────────────────────────────────────────┐
│  Chain executes sequentially:                               │
│  1. workspace-resolver  (reads .pi/cr3w/workspace.yaml)     │
│  2. feature-researcher  (explores codebase)                 │
│  3. feature-planner     (creates implementation plan)       │
│  4. ui-worker           (implements frontend)               │
│  5. api-worker          (implements backend)                │
│  6. test-writers        (writes tests)                      │
│  7. feature-validator   (verifies everything)               │
└─────────────────────────────────────────────────────────────┘
```

### Package Structure

```
cr3w/
  package.json          Pi package manifest (zero dependencies)
  AGENTS.md             Global agent context (auto-loaded by Pi)
  README.md             This file

  extensions/cr3w/      TypeScript extension
    index.ts            Commands (/cr3w:*) + cr3w_resolve tool

  skills/               7 skills (auto-discovered by Pi)
    cqrs-dotnet/          .NET CQRS patterns
    service-layer-dotnet/ .NET service layer patterns
    react-ui/             React implementation patterns
    angular-ui/           Angular implementation patterns
    dotnet-testing/       .NET testing patterns
    workspace-integration/ Project config resolution
    ticket-writer/          Work item ticket creation (stories, bugs, tasks)

  prompts/              20 prompt templates (invoked with /name)
    research.md  plan.md  investigate.md  bug.md  ticket.md
    implement.md  fix-bug.md  full-feature.md  weekly-report.md ...

  agents/               28 agent instruction sets
    feature-researcher.md  feature-planner.md  reporter.md
    bug-investigator.md  designer.md  ticket-writer.md ...

  chains/               14 multi-step workflow definitions
    feature-implementation.chain.md
    bug-fix.chain.md
    weekly-report.chain.md ...

  templates/            Project scaffolding
    workspace.yaml  context.md  AGENTS.md
```

### Configuration Layers

| Layer | Location | Purpose |
|-------|----------|---------|
| **Machine** | `~/.pi/agent/cr3w.json` | Obsidian vault path, git author, project path registry |
| **Project** | `<project>/.pi/cr3w/workspace.yaml` | Repos, tech stack, destinations |
| **Project** | `<project>/.pi/cr3w/context.md` | Domain knowledge, architecture notes |
| **Project** | `<project>/AGENTS.md` | Pi-level project instructions |
| **Package** | `<cr3w>/agents/*.md` | Shared agent behaviors |
| **Package** | `<cr3w>/chains/*.md` | Shared workflow recipes |

## Machine Configuration

Machine-specific settings live in `~/.pi/agent/cr3w.json`:

```json
{
  "obsidianVault": "/path/to/your/obsidian/vault",
  "gitAuthor": "YourGitUsername",
  "projects": {
    "my-project": "/path/to/my-project",
    "another-project": "/path/to/another"
  }
}
```

This file is auto-created during `/cr3w:onboard`. The `projects` map lets CR3W resolve `{project_path}` placeholders in workspace configs across different machines.

## For Teams

### Sharing project config

Once a project is onboarded, commit the generated files to the project repo:

```bash
git add .pi/cr3w/ AGENTS.md .pi/settings.json .pi/.gitignore
git commit -m "Add CR3W project config"
```

### New team member setup

```bash
# One-time: install CR3W + companion packages
pi install git:github.com/igor-lukashenya/cr3w
pi install npm:pi-sub-agent
pi install npm:pi-skillful
pi install npm:@eko24ive/pi-ask

# Clone the project (config is already committed)
git clone <project-repo>
cd my-project
pi
# Ready to use /research, /implement, /weekly-report, etc.
```

The only machine-specific step is that `~/.pi/agent/cr3w.json` gets created on first `/cr3w:onboard` - or team members can create it manually with their local paths.

## Development

### Working on CR3W locally

```bash
# Install as local package (changes reflect immediately)
pi install /path/to/cr3w

# Or run Pi from the cr3w directory
cd /path/to/cr3w
pi

# After modifying files, reload without restart
/reload
```

### Adding a new skill

1. Create `skills/<skill-name>/SKILL.md` with frontmatter (`name`, `description`)
2. Add instructions and reference docs in the skill directory
3. `/reload` to pick it up

### Adding a new prompt

1. Create `prompts/<name>.md` with frontmatter (`description`, optional `argument-hint`)
2. Reference agents via cr3w_resolve pattern
3. `/reload` to pick it up

### Adding a new agent

1. Create `agents/<name>.md` with agent instructions
2. Reference it from a prompt or chain
3. `/reload` to pick it up

## Migration from Old CR3W

If you used the previous PowerShell-based CR3W:

| Old | New |
|-----|-----|
| `pi-bootstrap.ps1` | `pi install /path/to/cr3w` |
| `pi-sync-projects.ps1` | Not needed - config lives in projects |
| `resolve-config.ps1` | `cr3w_resolve` tool (in extension) |
| `pi-doctor.ps1` | `/cr3w:doctor` |
| `.local/machine.projects.json` | `~/.pi/agent/cr3w.json` |
| `configs/<project>/` (central) | `<project>/.pi/cr3w/` (per-project) |
| Junction-based runtime | Pi native package system |
| Windows-only (PS1) | Cross-platform (TypeScript) |

The `legacy/` directory contains old scripts and configs for reference during migration.

## License

MIT
