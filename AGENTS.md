# Lavka Marketplace

Lavka (Library of Agents, Vault & Kits for AI) is a **plugin marketplace** for AI coding tools. The repo
root is a catalog, not a plugin. Each plugin under `plugins/<name>/` is an
[Agent Plugins 1.0.0](https://github.com/agentplugins/agent-plugins-spec)
package - a `plugin.json` at the plugin root plus **skills** (reusable
`SKILL.md` files following the
[Agent Skills open standard](https://code.visualstudio.com/docs/agent-customization/agent-skills)).
Per-client manifests are generated alongside them as compatibility shims, so
the same skills install from GitHub into Claude Code, Copilot CLI, Codex,
Cursor, opencode, and Pi.dev.

## Formatting Rules

- Never use em dashes or en dashes. Always use regular hyphens.
- Use plain ASCII characters for dashes in all generated text, code, documents, and messages.

## Repository Structure

```text
lavka-ai/
├── catalog.json                       # catalog identity + externally hosted plugins
├── agent-targets.json                 # tier -> model mapping per client
├── plugins/                           # one directory per plugin
│   ├── cr3w/                          # general-purpose toolkit
│   │   ├── plugin.json                # canonical manifest, owns the version
│   │   ├── agents.json                # agent definitions for this plugin
│   │   ├── skills/<skill>/SKILL.md    # the product
│   │   ├── agents/                    # GENERATED
│   │   ├── .claude-plugin|.codex-plugin|.cursor-plugin/plugin.json   # GENERATED
│   │   └── package.json, opencode/index.js   # GENERATED (opencode v2)
│   └── nutrient-analysis/             # project-specific plugin, same shape
├── .claude-plugin/marketplace.json    # GENERATED (Claude Code, Copilot CLI)
├── .cursor-plugin/marketplace.json    # GENERATED
├── .agents/plugins/marketplace.json   # GENERATED (Codex)
├── .opencode/                         # opencode v1 loader + install guide
├── package.json                       # opencode `main`, generated `pi.skills`
├── scripts/                           # validator, generators, scaffolder, bump, list, install
├── docs/                              # design specs
└── README.md                          # install instructions per plugin per tool
```

## How It Works

Each plugin's `plugin.json` is the single source of truth. Everything else a
client needs is generated from it:

- the per-plugin shims (`.claude-plugin/`, `.codex-plugin/`, `.cursor-plugin/`)
- the per-plugin opencode v2 package (`package.json`, `opencode/index.js`, from
  `scripts/templates/opencode-entry.js`)
- the three marketplace catalogs at the repo root
- the `pi.skills` array in `package.json`
- the per-client agent files in `plugins/<name>/agents/`

The manifest schema is closed: only `$schema`, `name`, `version`,
`description`, `author`, `homepage`, `repository`, `license`, `keywords`, and
`extensions` are allowed. Never add a tool-specific field. Client-specific data
goes under `extensions` keyed by a reverse-domain namespace
(`dev.cr3w.marketplace`, `com.openai.codex`, `com.cursor`), and client-specific
files go in a top-level reverse-domain directory (for example
`com.github.copilot/`), per spec section 8.

Every supported tool implements the Agent Skills open standard, so the skill
files are identical across tools. No build step and no per-tool skill
duplication.

## Rules

- **Never hand-edit a generated file.** That means anything in `agents/`, any
  `.claude-plugin/plugin.json`, `.codex-plugin/plugin.json`,
  `.cursor-plugin/plugin.json`, a plugin's `package.json` or `opencode/`, any
  `marketplace.json` under a dot-directory,
  and `pi.skills` in `package.json`. The hand-edited catalog is `catalog.json`
  at the root - never a root `marketplace.json`, which would shadow
  `.claude-plugin/marketplace.json` and make Copilot CLI reject the repo.
  Run `make manifests` / `make agents`;
  `make check` fails when a generated file has drifted.
- **Never hand-edit a version.** `make bump PLUGIN=<name> LEVEL=patch|minor|major`
  (or `VERSION=x.y.z`) rewrites the plugin manifest, regenerates everything
  derived, commits, and tags `<plugin>-v<x.y.z>`. Plugins version independently;
  the `package.json` version is the repo tooling version and tracks no plugin.
- **The repo root is not a plugin.** No `plugin.json`, `skills/`, or `agents/`
  at the root - `make check` fails on them.
- After any change, run `make check` (validation, generator drift, markdown
  lint).

## Adding a Plugin

```bash
make new-plugin NAME=obsidian DESC="Skills for my Obsidian knowledge base"
```

This writes the only file that cannot be derived (`plugin.json`) plus an empty
`agents.json`, a `using-<name>` bootstrap skill, and a `README.md`, then
regenerates every shim and catalog. Optional: `DISPLAY_NAME=`, `CATEGORY=`.

Choose the plugin by scope: general, reusable patterns belong in `cr3w`;
anything tied to one project, client, or personal system gets its own plugin so
it stays out of unrelated sessions. A plugin holding confidential material can
live in a separate repo and be listed in the `external` array of
`catalog.json` instead.

## Adding or Editing a Skill

- Each skill is a folder `plugins/<plugin>/skills/<name>/` containing `SKILL.md`.
- Frontmatter requires `name` (must equal the folder name, lowercase
  kebab-case) and `description` (say what it does and when to use it).
- Keep `SKILL.md` focused; move long reference material into sibling files the
  skill links to, so tools load context progressively.
- List the skill in that plugin's `using-<plugin>` bootstrap skill and README.

## Adding or Editing an Agent

Agents are a client extension in Agent Plugins 1.0.0 (section 8), not a
portable component type, so they are generated rather than written:

- Define the agent in the owning plugin's `agents.json`: `name`, the `skill` it
  delegates to (which must exist in the same plugin), an abstract `tier`
  (`cheap`, `balanced`, `frontier`), `description`, and canonical lowercase
  `tools`.
- Never put a model ID in an agent definition. Tiers map to concrete models per
  client in `agent-targets.json`; that mapping is the only place a vendor model
  name appears.
- Keep the agent body thin. Logic belongs in the skill so it stays portable
  across all six tools - an agent that restates the skill's steps will drift
  from it.

## Project Context

When a skill runs inside a target project, it reads that project's `.cr3w/`
folder if present:

- `.cr3w/context.md` - architecture and domain knowledge
- `.cr3w/workspace.yaml` - repos, tech stack, destinations

## Conventions

- Backend CQRS work loads `cqrs-dotnet`; service-layer backends load `service-layer-dotnet`.
- React frontends load `react-ui`; Angular loads `angular-ui`.
- .NET tests (xUnit/NSubstitute) load `dotnet-testing`.
