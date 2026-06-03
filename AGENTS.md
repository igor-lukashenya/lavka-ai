# CR3W Toolkit

CR3W is read as crew. This is a shared development toolkit for Pi agents.

## Formatting Rules

- Never use em dashes or en dashes. Always use regular hyphens.
- Use plain ASCII characters for dashes in all generated text, code, documents, and messages.

## Repository Structure

```text
cr3w/
├── agents/              # 30 agent instruction sets (loaded by prompts/chains)
│   ├── scout.md         # Codebase exploration
│   ├── designer.md      # Feature design
│   ├── api-worker.md    # Backend implementation
│   ├── ui-worker.md     # Frontend implementation
│   ├── bug-investigator.md
│   └── ...              # See full list with: ls agents/
├── prompts/             # 19 prompt templates (user-facing /commands)
│   ├── scout.md         # /scout
│   ├── implement.md     # /implement
│   ├── ticket.md        # /ticket
│   └── ...              # Each maps to a /command
├── chains/              # 14 multi-step workflow definitions
│   ├── feature-implementation.chain.md
│   ├── bug-fix.chain.md
│   └── ...              # Sequential agent pipelines
├── skills/              # 8 domain skills (auto-discovered by Pi)
│   ├── cqrs-dotnet/SKILL.md
│   ├── service-layer-dotnet/SKILL.md
│   ├── react-ui/SKILL.md
│   ├── angular-ui/SKILL.md
│   ├── dotnet-testing/SKILL.md
│   ├── ticket-writer/SKILL.md
│   ├── workspace-integration/SKILL.md
│   └── na-search-index/SKILL.md
├── extensions/cr3w/     # Pi extension (commands + cr3w_resolve tool)
│   └── index.ts
├── templates/           # Scaffolding for /cr3w:onboard
│   ├── AGENTS.md        # Project AGENTS.md template
│   ├── context.md       # Project context template
│   └── workspace.yaml   # Workspace config template
├── docs/                # Internal development docs
├── legacy/              # Deprecated configs (do not modify)
├── .pi/cr3w/            # This project's own CR3W config
│   ├── workspace.yaml
│   └── context.md
├── package.json         # Pi package manifest (@cr3w/toolkit)
├── Makefile             # lint, lint-fix, install, release-*
└── README.md            # Human-facing documentation
```

### Key Relationships

- A **prompt** (`prompts/scout.md`) defines a `/command` and loads an **agent** (`agents/scout.md`)
- A **chain** (`chains/bug-fix.chain.md`) orchestrates multiple agents in sequence
- **Skills** are standalone - they auto-attach when the task matches or are invoked inline
- The **extension** (`extensions/cr3w/index.ts`) registers `/cr3w:*` commands and the `cr3w_resolve` tool

## How CR3W Works

CR3W provides shared skills, prompts, agents, and chains as a Pi package. It can be installed globally or per-project.

### Quick Setup

- **New project**: Run `/cr3w:onboard` from your project root
- **Quick init**: Run `/cr3w:init` for defaults without questions
- **Health check**: Run `/cr3w:doctor` to validate setup
- **Weekly report**: Run `/cr3w:report <project>` or use `/weekly-report`

### Project Configuration

Each project stores its own config in `.pi/cr3w/`:

- `workspace.yaml` - repos, tech stack, destinations
- `context.md` - domain knowledge for agents

Machine-specific paths live in `~/.pi/agent/cr3w.json`.

## Available Commands

### Single-Step Workflows

| Command | Description |
|---------|-------------|
| `/onboard` | Onboard a project - scan and generate config |
| `/scan` | Scan project structure and detect tech stack |
| `/scout` | Explore codebase - trace code paths, find patterns, map dependencies |
| `/clarify` | Grill me on requirements - ask probing questions until scope is clear |
| `/bug` | Investigate a bug - trace root cause |
| `/ticket` | Write a work item ticket (story, bug, task) |
| `/review` | Generate a code review checklist |
| `/standup` | Generate daily standup log from git activity |
| `/release` | Generate release notes from git tags |

### Multi-Step Workflows (Chains)

| Command | Description |
|---------|-------------|
| `/implement` | Full feature: scout -> plan -> implement UI + API -> test |
| `/implement-api` | API-only: scout -> plan -> implement backend -> test |
| `/fix-bug` | Bug fix: investigate -> root cause -> fix -> regression test |
| `/full-feature` | Discovery to delivery: scout -> design -> implement -> test |
| `/investigate-and-plan` | Scout -> save findings -> design -> Jira tickets |
| `/investigate-and-ticket` | Clarify -> design (with codebase exploration + grill) -> generate tickets |
| `/design` | Design from existing scout findings -> generate Jira tickets |
| `/do-ticket` | Implement a Jira ticket from existing design |
| `/pre-release` | Review + dependency audit + release notes + readiness |
| `/weekly-report` | Git-based weekly engineering report |
| `/end-of-week` | Weekly status reports + personal synthesis |

### Extension Commands

| Command | Description |
|---------|-------------|
| `/cr3w:onboard` | Interactive onboarding wizard with questions |
| `/cr3w:init` | Quick init with auto-detected defaults |
| `/cr3w:doctor` | Validate CR3W setup and config health |
| `/cr3w:report` | Generate weekly report for a project |

## Available Skills

Skills load automatically when the task matches, or invoke with `/skill:name`:

| Skill | Use When |
|-------|----------|
| `cqrs-dotnet` | Implementing backend features in CQRS .NET projects |
| `service-layer-dotnet` | Implementing backend features in service-layer .NET projects |
| `react-ui` | Implementing React frontend features |
| `angular-ui` | Implementing Angular frontend features |
| `dotnet-testing` | Writing .NET tests (xUnit, NSubstitute) |
| `workspace-integration` | Understanding project structure, repo paths, destinations |
| `ticket-writer` | Creating work item tickets (stories, bugs, tasks) for any project |

## Working with Project Context

- If the current project contains `.pi/cr3w/context.md`, read it for deep architecture and domain context.
- If the current project contains `.pi/cr3w/workspace.yaml`, use it for repo names, destinations, and workspace mappings.
- Use `cr3w_resolve` tool to get paths and config programmatically.
- Prefer project-local context over generic assumptions.

## Agent Orchestration

CR3W agents run as isolated subprocesses via the `pi-sub-agent` package:

- **Sequential chains**: Agents run one after another, passing output via `{previous}` placeholder
- **Parallel execution**: Independent agents (e.g., ui-worker + api-worker) run simultaneously
- **Mixed**: Scout -> Plan (sequential), then UI + API (parallel), then Validate (sequential)

Agents are defined in `agents/*.md` with frontmatter specifying model, tools, and scope.
Chains are defined in `chains/*.chain.md` describing multi-step workflows.

For full details on creating agents, chains, and parallel workflows, see `docs/agent-development.md`.

## Development Rules

- **Always edit files in the repo (`C:/My Projects/cr3w`), never in the Pi package root.**
  The Pi root (`~/.pi/agent/git/github.com/igor-lukashenya/cr3w`) is the installed copy.
  After making changes in this repo, reinstall the package to update the Pi root.
- Do not use the Pi root directory or resolved skill paths for editing.
- Use `cr3w_resolve` only for reading context, not for locating files to edit.

## Conventions

- Most backend APIs use CQRS patterns. Load `cqrs-dotnet` when implementing backend features.
- React frontends should use `react-ui`.
- Angular work should use `angular-ui`.
- Backend testing commonly uses xUnit. Load `dotnet-testing` when writing or updating tests.
- For new/unregistered projects, use `/cr3w:onboard` or `/scan` to set up.
