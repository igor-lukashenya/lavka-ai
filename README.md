# CR3W Toolkit

CR3W (read as "crew") is a portable library of domain skills for AI coding
tools. Write a skill once, install it from GitHub, and use it in every tool you
work in.

## What It Does

- **Domain Skills** - Patterns for CQRS .NET, service-layer .NET, React,
  Angular, and xUnit testing
- **One source, every tool** - The same `SKILL.md` files install into Claude
  Code, Copilot CLI, Codex, Cursor, opencode, and Pi.dev
- **Project Context** - Skills read a project's `.cr3w/` folder for
  architecture and domain knowledge when present

## Standards

CR3W is an [Agent Plugins 1.0.0](https://github.com/agentplugins/agent-plugins-spec)
package: a root `plugin.json` manifest plus skills discovered from `skills/`.
The skills themselves follow the
[Agent Skills open standard](https://code.visualstudio.com/docs/agent-customization/agent-skills)
(a `SKILL.md` folder with `name` + `description` frontmatter).

Any client that implements Agent Plugins can install CR3W straight from this
repo with no tool-specific wiring. The per-tool manifests below are kept as
compatibility shims for clients that still read their own manifest location,
and for marketplace listings - plugin discovery and marketplaces are outside
the Agent Plugins spec. Every manifest points at the same `skills/` folder.

## Supported Tools

Each tool installs CR3W **directly from this GitHub repo** - no cloning
required:

| Tool | Install source | Status |
|------|---------------|--------|
| Copilot CLI | Plugin marketplace (`.claude-plugin`) | Supported |
| Claude Code | Plugin marketplace (`.claude-plugin`) | Supported |
| Codex CLI | Plugin marketplace (`.agents/plugins` + `.codex-plugin`) | Supported |
| Cursor | Plugin marketplace (`.cursor-plugin`) | Supported |
| opencode | Git-backed plugin (`.opencode/`) | Supported |
| Pi.dev | Package system (`package.json` `pi`) | Supported |

Clients that read the portable manifest use root `plugin.json` and `skills/`
directly.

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
# Register marketplace, then install
codex plugin marketplace add igor-lukashenya/cr3w
codex plugin install cr3w
```

Or run `/plugins`, search for "cr3w", and select Install.

### Cursor

In the editor, run `/add-plugin` and search for "cr3w". On Teams/Enterprise,
add it under **Dashboard → Settings → Plugins → Team Marketplaces → Import** by
pasting the repo URL `https://github.com/igor-lukashenya/cr3w`.

### opencode

Add CR3W to the `plugin` array in your `opencode.json` (global or project):

```json
{
  "plugin": ["@cr3w/toolkit@git+https://github.com/igor-lukashenya/cr3w.git"]
}
```

Restart opencode. See [.opencode/INSTALL.md](.opencode/INSTALL.md) for
verification, updating, and Windows notes.

### Pi.dev

```bash
# Install the package (auto-discovers skills)
pi install git:github.com/igor-lukashenya/cr3w

# Update to latest
pi update
```

Pi discovers the skills from the package's `pi.skills` entry automatically.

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
| `weekly-status` | Generating manager-facing weekly status reports |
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

Each tool pulls updates from GitHub through its native mechanism:

- **Copilot CLI**: `copilot plugin update cr3w`
- **Claude Code**: `/plugin update cr3w`
- **Codex CLI**: `codex plugin marketplace upgrade` (or `/plugins` → update)
- **Cursor**: update from the plugin panel / marketplace
- **opencode**: restart; if a new commit is not picked up, clear the package
  cache or reinstall (see [.opencode/INSTALL.md](.opencode/INSTALL.md))
- **Pi.dev**: `pi update`

## Repository Structure

```
cr3w/
├── plugin.json          # Agent Plugins 1.0.0 manifest (the portable one)
├── skills/              # Domain skills (Agent Skills open standard) - the product
├── .claude-plugin/      # Marketplace manifest for Copilot CLI & Claude Code
├── .codex-plugin/       # Plugin manifest for Codex CLI
├── .agents/plugins/     # Marketplace manifest read by Codex (cross-agent)
├── .cursor-plugin/      # Plugin + marketplace manifest for Cursor
├── .opencode/           # opencode plugin + install guide
├── package.json         # opencode `main` + Pi `skills` wiring
├── scripts/             # Conformance validator + version sync
└── docs/                # Design specs
```

Client-specific files, if CR3W ever needs them, belong in a top-level
reverse-domain directory (for example `com.github.copilot/`) per Agent Plugins
section 8.

## Development

There is no build step - skills are plain `SKILL.md` files. To add a skill,
create `skills/<name>/SKILL.md` with `name` (matching the folder) and
`description` frontmatter, then:

```bash
npm install       # dev dependency: markdownlint only
npm run validate  # Check Agent Plugins 1.0.0 conformance
npm run lint      # Lint markdown files
npm run check     # Both
```

`npm run validate` checks the root manifest against the closed Agent Plugins
manifest schema, verifies every `skills/*/SKILL.md` is discoverable and names
itself after its folder, and warns when a compatibility manifest's version
drifts from `plugin.json`.

### Releasing

The version lives in seven manifests, so bump it with make rather than by hand:

```bash
make bump-patch            # 2.1.0 -> 2.1.1
make bump-minor            # 2.1.0 -> 2.2.0
make bump-major            # 2.1.0 -> 3.0.0
make bump VERSION=2.5.0    # explicit version

make sync-version          # realign manifests, no commit or tag
```

Each `bump` target rewrites `package.json`, `plugin.json`, and every per-tool
manifest, then creates one `Release vX.Y.Z` commit and tag. A marketplace's own
`metadata.version` is the catalog version and is left alone. Push the tag with
`git push --follow-tags`.

## License

MIT
