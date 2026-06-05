# CR3W Toolkit

CR3W (read as "crew") is a shared development toolkit providing domain-specific
skills, agents, and workflows for AI coding tools.

## What It Does

- **Domain Skills** - Patterns for CQRS .NET, React, Angular, xUnit testing
- **Agents** - Specialized AI agents for reporting, scouting, implementation
- **Workflows** - Multi-step chains (feature implementation, bug fix, weekly report)
- **Project Context** - Per-project architecture and domain knowledge

## Supported Tools

| Tool | Install Method | Status |
|------|---------------|--------|
| Copilot CLI | Plugin marketplace | Supported |
| Claude Code | Plugin marketplace | Supported |
| Codex CLI | Plugin marketplace | Supported |
| Cursor | Plugin marketplace | Supported |
| Pi.dev | Package system | Supported |

## Installation

### Copilot CLI

```bash
# Register marketplace
copilot plugin marketplace add igor-lukashenya/cr3w

# Install plugin
copilot plugin install cr3w@cr3w
```

### Claude Code

```bash
# Register marketplace
/plugin marketplace add igor-lukashenya/cr3w

# Install plugin
/plugin install cr3w@cr3w
```

### Codex CLI

```bash
/plugins
# Search for "cr3w", select Install
```

### Pi.dev

```bash
# Install package (global)
pi install git:github.com/igor-lukashenya/cr3w

# Or install to project only (shared with team)
pi install -l git:github.com/igor-lukashenya/cr3w

# Update to latest
pi update
```

Pi auto-discovers skills, agents, prompts, and chains from the package.

## Optional: Install Agents

For tools that support custom agents (Copilot CLI, Pi.dev), install agents to
the platform-specific location:

```bash
npx @cr3w/toolkit install-agents --target copilot
npx @cr3w/toolkit install-agents --target pi
npx @cr3w/toolkit install-agents --target both
```

List installed agents:

```bash
npx @cr3w/toolkit list-agents
```

## Available Skills

| Skill | Use When |
|-------|----------|
| `cqrs-dotnet` | Implementing .NET backend with CQRS (MediatR, commands, queries) |
| `service-layer-dotnet` | Implementing .NET backend with service layer pattern |
| `react-ui` | Building React frontend features |
| `angular-ui` | Building Angular frontend features |
| `dotnet-testing` | Writing xUnit tests with NSubstitute |
| `ticket-writer` | Creating work item tickets |
| `workspace-integration` | Understanding multi-repo project structure |
| `na-search-index` | Nutrient Analysis search index (domain-specific) |
| `using-cr3w` | Bootstrap - lists all available skills and when to use them |

## Project Setup

To add CR3W context to a project, create a `.cr3w/` folder:

```
your-project/
├── .cr3w/
│   ├── context.md        # Architecture, domain knowledge
│   └── workspace.yaml    # Repos, tech stack, team
└── ...
```

The `using-cr3w` skill tells the AI to read these files for project-specific guidance.

## Updating

Each tool handles updates through its native mechanism:

- **Copilot CLI**: `copilot plugin update cr3w`
- **Claude Code**: `/plugin update cr3w`
- **Pi.dev**: Auto-updates on session start

## Repository Structure

```
cr3w/
├── skills/              # Domain skills (auto-discovered by all tools)
├── agents/              # Agent definitions (31 agents)
├── chains/              # Multi-step workflows (14 chains)
├── prompts/             # Prompt templates (19 prompts)
├── hooks/               # Session lifecycle hooks
├── templates/           # Project scaffolding templates
├── .claude-plugin/      # Copilot/Claude/Codex plugin manifest
├── .codex-plugin/       # Codex-specific manifest
├── .cursor-plugin/      # Cursor-specific manifest
├── src/                 # CLI utility (install-agents)
└── docs/                # Internal documentation
```

## Development

```bash
npm install
npm run build    # Build CLI utility
npm run lint     # Lint markdown files
```

## License

MIT
