# CR3W Toolkit

CR3W is read as crew. This is a shared development toolkit for Pi agents.

## Formatting Rules

- Never use em dashes or en dashes. Always use regular hyphens.
- Use plain ASCII characters for dashes in all generated text, code, documents, and messages.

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
| `/research` | Research a feature - explore codebase, find patterns |
| `/plan` | Plan a feature implementation with detailed steps |
| `/investigate` | Deep technical investigation |
| `/bug` | Investigate a bug - trace root cause |
| `/ticket` | Write a work item ticket (story, bug, task) |
| `/review` | Generate a code review checklist |
| `/standup` | Generate daily standup log from git activity |
| `/release` | Generate release notes from git tags |

### Multi-Step Workflows (Chains)

| Command | Description |
|---------|-------------|
| `/implement` | Full feature: research -> plan -> implement UI + API -> test |
| `/implement-api` | API-only: research -> plan -> implement backend -> test |
| `/fix-bug` | Bug fix: investigate -> root cause -> fix -> regression test |
| `/full-feature` | Discovery to delivery: investigate -> design -> implement -> test |
| `/investigate-and-plan` | Research -> save findings -> design -> Jira tickets |
| `/design` | Design from existing research -> generate Jira tickets |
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
| `story-writer` | Creating work item tickets (stories, bugs, tasks) for any project |

## Working with Project Context

- If the current project contains `.pi/cr3w/context.md`, read it for deep architecture and domain context.
- If the current project contains `.pi/cr3w/workspace.yaml`, use it for repo names, destinations, and workspace mappings.
- Use `cr3w_resolve` tool to get paths and config programmatically.
- Prefer project-local context over generic assumptions.

## Conventions

- Most backend APIs use CQRS patterns. Load `cqrs-dotnet` when implementing backend features.
- React frontends should use `react-ui`.
- Angular work should use `angular-ui`.
- Backend testing commonly uses xUnit. Load `dotnet-testing` when writing or updating tests.
- For new/unregistered projects, use `/cr3w:onboard` or `/scan` to set up.
