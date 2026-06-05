# CR3W - MCP Development Toolkit

CR3W (crew) is an MCP server that provides development skills, workflows, and project context to AI tools. Install it once and get access to implementation patterns, workflow automation, and project management across .NET, React, and Angular projects.

## Quick Start

### 1. Build (first time)

```bash
git clone https://github.com/igor-lukashenya/cr3w.git
cd cr3w
npm install
npm run build
```

### 2. Configure in your AI tool

**Copilot CLI** - add to your MCP config:

```json
{
  "servers": {
    "cr3w": {
      "command": "node",
      "args": ["/path/to/cr3w/dist/index.js"],
      "env": {
        "CR3W_OBSIDIAN_VAULT": "/path/to/vault",
        "CR3W_GIT_AUTHOR": "your-github-username"
      }
    }
  }
}
```

**From GitHub (no local clone needed):**

```json
{
  "servers": {
    "cr3w": {
      "command": "npx",
      "args": ["-y", "github:igor-lukashenya/cr3w"],
      "env": {
        "CR3W_GIT_AUTHOR": "your-github-username"
      }
    }
  }
}
```

### 3. Set up a project

Tell your AI tool: "Set up cr3w for this project" - it will scan the directory and generate `.cr3w/` config.

## What It Provides

### Tools

| Tool | Purpose |
|------|---------|
| `get_workflow` | Get step-by-step workflow instructions |
| `get_agent_instructions` | Get agent role instructions |
| `list_available` | List skills, workflows, or agents |
| `resolve_project_context` | Get project config and domain knowledge |
| `resolve_machine_config` | Get machine-level settings |
| `onboard_project` | Set up CR3W for a new project |
| `finalize_onboard` | Complete interactive onboarding |
| `doctor` | Validate setup health |
| `generate_instructions` | Generate AI-tool instruction file |

### Resources (on-demand knowledge)

- `cr3w://skills/{name}` - Implementation patterns (cqrs-dotnet, react-ui, angular-ui, etc.)
- `cr3w://agents/{name}` - Agent role instructions
- `cr3w://workflows/{name}` - Multi-step workflow definitions

### Prompts

- `implement` - Full feature implementation workflow
- `fix-bug` - Bug investigation and fix
- `ticket` - Write a work item ticket
- `weekly-report` - Engineering weekly report
- `investigate` - Deep technical investigation

## Configuration

### Project config (committed to repo)

```
my-project/.cr3w/
  workspace.yaml    # Tech stack, repos, conventions
  context.md        # Domain knowledge
```

### Machine config (per-machine, not committed)

`~/.cr3w/config.json`:

```json
{
  "obsidianVault": "/path/to/vault",
  "gitAuthor": "your-username",
  "projects": {
    "my-app": "/path/to/my-app"
  }
}
```

### Environment variable overrides

- `CR3W_OBSIDIAN_VAULT` - Obsidian vault path
- `CR3W_GIT_AUTHOR` - Git author username
- `CR3W_PROJECTS_ROOT` - Projects root directory

## Available Skills

| Skill | Use When |
|-------|----------|
| `cqrs-dotnet` | .NET CQRS backend features |
| `service-layer-dotnet` | .NET service/repository pattern |
| `react-ui` | React frontend features |
| `angular-ui` | Angular frontend features |
| `dotnet-testing` | .NET tests (xUnit, NSubstitute) |
| `workspace-integration` | Project structure resolution |
| `ticket-writer` | Creating work item tickets |

## Development

```bash
# Watch mode (rebuild on changes)
npm run dev

# Point your AI tool to local build:
# "command": "node", "args": ["C:/My Projects/cr3w/dist/index.js"]
```

## License

MIT
