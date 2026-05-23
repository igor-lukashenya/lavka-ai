# Cross-Project Agent Context

CR3W is read as crew.

## Formatting Rules
- Never use em dashes or en dashes. Always use regular hyphens.
- Use plain ASCII characters for dashes in all generated text, code, documents, and messages.

## Shared Working Model
- CR3W is the source-of-truth for the shared Pi runtime.
- Launch Pi from the real project root when doing project work so sessions, file references, and project context stay scoped correctly.
- Shared agents, chains, and skills come from the global user runtime generated from CR3W.
- Each project can add local limits, requirements, and overrides through its own `AGENTS.md` and `.pi/` files.

## Available Prompt Commands
Type `/` followed by the command name to invoke these workflows:

### Single-Agent Commands
| Command | Description |
|---------|-------------|
| `/onboard` | Onboard a new project into CR3W (scan and generate config) |
| `/scan` | Scan project structure and detect tech stack |
| `/research` | Research a feature - explore codebase, find patterns |
| `/plan` | Plan a feature implementation with detailed steps |
| `/investigate` | Deep technical investigation |
| `/bug` | Investigate a bug - trace root cause |
| `/ticket` | Write a Jira story or ticket |
| `/review` | Generate a code review checklist |
| `/standup` | Generate daily standup log from git activity |
| `/release` | Generate release notes from git tags |

### Chain Commands (multi-step workflows)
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
| `na-story-writer` | Creating Jira stories for Nutrient Analysis |

## Project Deep Context
- If the current project contains `.pi/cr3w/context.md`, read it when you need deeper architecture, domain, or repo-structure context.
- If the current project contains `.pi/cr3w/workspace.yaml`, use it when you need repo names, destinations, or workspace mappings.
- Prefer the current project root context over generic cross-project assumptions.

## Conventions
- Most backend APIs use CQRS patterns. Load `cqrs-dotnet` when implementing backend features in those projects.
- React frontends should use `react-ui`.
- Angular work should use `angular-ui`.
- Backend testing commonly uses xUnit. Load `dotnet-testing` when writing or updating tests.
- For new/unregistered projects, use `/onboard` or `/scan` to set up CR3W integration.
