# CR3W Toolkit

CR3W (read as "crew") is a portable library of domain skills for AI coding
tools. It is an
[Agent Plugins 1.0.0](https://github.com/agentplugins/agent-plugins-spec)
package - a root `plugin.json` manifest plus **skills only** (reusable
`SKILL.md` files following the
[Agent Skills open standard](https://code.visualstudio.com/docs/agent-customization/agent-skills)).
Per-tool manifests are kept alongside it as compatibility shims so the same
skills install from GitHub into Claude Code, Copilot CLI, Codex, Cursor,
opencode, and Pi.dev.

## Formatting Rules

- Never use em dashes or en dashes. Always use regular hyphens.
- Use plain ASCII characters for dashes in all generated text, code, documents, and messages.

## Repository Structure

```text
cr3w/
├── plugin.json          # Agent Plugins 1.0.0 manifest (portable, canonical)
├── skills/              # Domain skills (SKILL.md, open standard) - the product
├── agents/              # Generated client agents (never edit by hand)
├── agent-sources/       # agents.json + targets.json (tier -> model per client)
│   ├── using-cr3w/      # Bootstrap skill (lists the others)
│   ├── cqrs-dotnet/
│   ├── service-layer-dotnet/
│   ├── react-ui/
│   ├── angular-ui/
│   ├── dotnet-testing/
│   ├── ticket-writer/
│   ├── workspace-integration/
│   ├── weekly-status/
│   └── na-search-index/
├── .claude-plugin/      # Marketplace manifest for Claude Code & Copilot CLI
├── .codex-plugin/       # Plugin manifest for Codex CLI
├── .agents/plugins/     # Marketplace manifest read by Codex (cross-agent)
├── .cursor-plugin/      # Plugin + marketplace manifest for Cursor
├── .opencode/           # opencode plugin (registers skills/) + install guide
├── package.json         # opencode `main` + Pi `skills` wiring
├── scripts/             # conformance validator, version sync, agent generator
├── docs/                # Design specs
└── README.md            # Install instructions per tool
```

## How CR3W Works

Root `plugin.json` is the canonical manifest. It targets Agent Plugins 1.0.0
(the published release), whose manifest schema is closed: only `$schema`,
`name`, `version`, `description`, `author`, `homepage`, `repository`,
`license`, `keywords`, and `extensions` are allowed. Never add a tool-specific
field there - client-specific data goes under `extensions` keyed by a
reverse-domain namespace, and client-specific files go in a top-level
reverse-domain directory (for example `com.github.copilot/`).

Every supported tool implements the Agent Skills open standard, so the skill
files in `skills/` are identical across tools. Clients that read the portable
manifest load `plugin.json` + `skills/` directly; the rest install from this
GitHub repo through their own plugin/marketplace mechanism (see `README.md`),
and each of those manifests points at the same `skills/` folder. Plugin
discovery and marketplaces are outside the Agent Plugins spec, which is why the
per-tool manifests stay. No build step and no per-tool skill duplication.

Never hand-edit a version. `make bump-patch` / `bump-minor` / `bump-major`, or
`make bump VERSION=x.y.z`, rewrite it across `package.json`, `plugin.json`, and
every per-tool manifest in one commit and tag; `make sync-version` realigns
them without committing. `npm run validate` warns when any of them drift.

## Adding or Editing a Skill

- Each skill is a folder `skills/<name>/` containing `SKILL.md`.
- Frontmatter requires `name` (must equal the folder name, lowercase
  kebab-case) and `description` (say what it does and when to use it).
- Keep `SKILL.md` focused; move long reference material into sibling files the
  skill links to, so tools load context progressively.
- After editing, run `npm run check` (manifest validation, agent generation
  check, and markdown lint).

## Adding or Editing an Agent

Agents are a client extension in Agent Plugins 1.0.0 (section 8), not a
portable component type, so they are generated rather than written:

- Define the agent in `agent-sources/agents.json`: `name`, the `skill` it
  delegates to, an abstract `tier` (`cheap`, `balanced`, `frontier`),
  `description`, and canonical lowercase `tools`.
- Never put a model ID in an agent definition. Tiers map to concrete models per
  client in `agent-sources/targets.json`; that mapping is the only place a
  vendor model name appears.
- Never hand-edit files in `agents/` or any `com.<vendor>.<client>/agents/`
  directory. Run `make agents` (or `npm run agents`); `make check` fails when a
  generated file has drifted.
- Keep the agent body thin. Logic belongs in the skill so it stays portable
  across all six tools - an agent that restates the skill's steps will drift
  from it.
- Client-specific files go in a top-level reverse-domain directory owned by that
  client (for example `com.github.copilot/`), per spec section 8.2.

## Project Context

When a skill runs inside a target project, it reads that project's `.cr3w/`
folder if present:

- `.cr3w/context.md` - architecture and domain knowledge
- `.cr3w/workspace.yaml` - repos, tech stack, destinations

## Conventions

- Backend CQRS work loads `cqrs-dotnet`; service-layer backends load `service-layer-dotnet`.
- React frontends load `react-ui`; Angular loads `angular-ui`.
- .NET tests (xUnit/NSubstitute) load `dotnet-testing`.
