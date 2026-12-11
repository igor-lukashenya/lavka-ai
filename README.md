# Lavka

Lavka - Library of Agents, Vault & Kits for AI. A plugin marketplace for AI
coding tools. Each plugin is a portable library of
skills that installs from this repo into Claude Code, Copilot CLI, Codex,
Cursor, opencode, and Pi.dev. Quickest start: `npx skills add igor-lukashenya/lavka-ai`
(see [Installation](#installation)).

## Plugins

| Plugin | What it is | Install |
|--------|-----------|---------|
| `cr3w` | General-purpose toolkit: CQRS .NET, service-layer .NET, React, Angular, xUnit testing, ticket writing, weekly status | `/plugin install cr3w@lavka-ai` |
| `nutrient-analysis` | Project skills for Nutrient Analysis (search index, domain conventions) | `/plugin install nutrient-analysis@cr3w` |

Run `make list` for the live catalog, or `make list PLUGIN=<name>` for that
plugin's install command in every supported tool.

Plugins install independently, so a project-specific plugin stays out of
sessions that have nothing to do with that project.

## Standards

Every plugin is an
[Agent Plugins 1.0.0](https://github.com/agentplugins/agent-plugins-spec)
package: a `plugin.json` manifest at the plugin root plus skills discovered
from `skills/`, per spec section 4.1. The skills follow the
[Agent Skills open standard](https://code.visualstudio.com/docs/agent-customization/agent-skills)
(a `SKILL.md` folder with `name` + `description` frontmatter), so the same
files work in every tool with no per-tool duplication.

Plugin discovery and marketplaces are outside the Agent Plugins spec, which is
why per-client catalog files exist alongside the portable manifests. They are
all generated from each plugin's `plugin.json` - see
[Repository layout](#repository-layout).

## Installation

### Quick install (npx skills)

```bash
npx skills add igor-lukashenya/lavka-ai                      # every skill
npx skills add igor-lukashenya/lavka-ai --skill ticket-writer  # one skill
```

This installs the skills only, with no agents and no per-client plugin shims.
Use the full install below for those. A private repo needs git credentials
(a token or SSH) for this too.

### Full install (plugins and agents)

One command, no clone. It registers the marketplace and installs the plugins
into every AI tool it finds:

```bash
curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh
```

Pass options after `sh -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh -s -- cr3w                 # just the toolkit
curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh -s -- --tool claude cr3w   # one tool
curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh -s -- --ssh                # fetch over SSH
curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh -s -- --list               # what is available
```

It needs `bash`, `node`, `curl`, and `tar`. It downloads the repo into a
temporary folder, runs `scripts/install.sh`, and removes the folder. Set
`LAVKA_REF=<branch-or-tag>` before `sh` to install from a branch or a release
tag, for example `curl ... | LAVKA_REF=cr3w-v3.6.0 sh`.

#### From a clone

Contributors, or anyone who wants `--local`, can run the same script from a
clone:

```bash
git clone https://github.com/igor-lukashenya/lavka-ai.git
cd lavka-ai
./scripts/install.sh                      # every plugin, every detected tool
./scripts/install.sh cr3w                 # just the toolkit
./scripts/install.sh --tool claude cr3w   # one tool
./scripts/install.sh --list               # what is available
```

The clients fetch the marketplace over HTTPS by default. Other flags: `--ssh`
to fetch over SSH instead, and `--local` to register this working copy rather
than GitHub, which is what you want while developing a plugin.
`make install-plugins PLUGINS=cr3w TOOL=claude` wraps the same script and
accepts `SSH=1`.

Re-running it is safe: an already-registered marketplace is refreshed rather
than re-added, and an already-installed plugin is left alone.

### Using SSH instead

Clone over SSH and pass `--ssh`:

```bash
git clone git@github.com:igor-lukashenya/lavka-ai.git
cd lavka-ai
./scripts/install.sh --ssh
```

The script probes `ssh -T git@github.com` first and tells you to drop `--ssh`
if it does not authenticate. SSH works for a private repo once that probe
succeeds.

### Manual install

Add the marketplace once, then install the plugins you want. Both `claude` and
`copilot` accept HTTPS or SSH URLs directly, so no clone is needed.

#### Claude Code

```bash
claude plugin marketplace add https://github.com/igor-lukashenya/lavka-ai.git
claude plugin install cr3w@lavka-ai
claude plugin install nutrient-analysis@cr3w
```

SSH: `claude plugin marketplace add git@github.com:igor-lukashenya/lavka-ai.git`

The same works in-session as `/plugin marketplace add` and `/plugin install`.
For a large marketplace, `--sparse .claude-plugin plugins` limits the checkout.

#### Copilot CLI

```bash
copilot plugin marketplace add https://github.com/igor-lukashenya/lavka-ai.git
copilot plugin install cr3w@lavka-ai
```

SSH: `copilot plugin marketplace add ssh://git@github.com/igor-lukashenya/lavka-ai.git`.
Copilot needs the `ssh://` URL form rather than the `git@host:path` form.

#### Codex CLI

```bash
codex plugin marketplace add igor-lukashenya/lavka-ai
codex plugin install cr3w
```

Or run `/plugins`, search for the plugin, and select Install.

#### Cursor

Run `/add-plugin` and search for the plugin name. On Teams/Enterprise, add it
under **Dashboard -> Settings -> Plugins -> Team Marketplaces -> Import** by
pasting `https://github.com/igor-lukashenya/lavka-ai`.

#### opencode

opencode v2 installs plugins as packages. Each plugin in this repo is one, so
select it with the `::path:` subdirectory selector:

```bash
opencode plugin add 'github:igor-lukashenya/lavka-ai::path:plugins/cr3w'
opencode plugin add 'github:igor-lukashenya/lavka-ai::path:plugins/nutrient-analysis'
```

Add `#<tag>` before `::path:` to pin a release, for example
`github:igor-lukashenya/lavka-ai#cr3w-v3.0.0::path:plugins/cr3w`. For SSH, use
`git+ssh://git@github.com/igor-lukashenya/lavka-ai.git#main::path:plugins/cr3w`.

Each plugin registers its skills and injects its `using-*` bootstrap into the
session context. Use `opencode plugin list`, `update`, and `remove` to manage
them.

On opencode v1, use the git-backed loader instead; see
[.opencode/INSTALL.md](.opencode/INSTALL.md), which also covers selecting
plugins with `CR3W_PLUGINS`.

#### Pi.dev

```bash
pi install git:github.com/igor-lukashenya/lavka-ai
```

Pi has no per-plugin selection, so it loads the skills of every plugin in the
repo from the package's `pi.skills` entry.

### Updating

```bash
claude plugin marketplace update lavka-ai && claude plugin update cr3w
copilot plugin marketplace update lavka-ai && copilot plugin update cr3w
```

Or just re-run `./scripts/install.sh`. If you used npx, run `npx skills update`.

## Creating a plugin

One command scaffolds a plugin and wires it into every catalog:

```bash
make new-plugin NAME=obsidian DESC="Skills for my Obsidian knowledge base"
```

That writes `plugins/obsidian/` with a `plugin.json`, an empty `agents.json`,
a `using-obsidian` bootstrap skill, and a `README.md`, then regenerates the
per-client shims and all three marketplace catalogs. Add skills under
`plugins/obsidian/skills/<skill-name>/SKILL.md`, list them in the bootstrap,
and run `make check`.

Optional flags: `DISPLAY_NAME=`, `CATEGORY=`. Pass `--no-bootstrap` to
`scripts/new-plugin.mjs` directly to skip the bootstrap skill.

### Plugins in another repository

A plugin holding confidential domain knowledge does not have to live here. Add
it to the `external` array in `catalog.json` and it appears in every catalog
without its contents being in this repo:

```json
{
  "external": [
    {
      "name": "acme-internal",
      "description": "Skills for the Acme platform",
      "version": "1.0.0",
      "source": { "type": "github", "repo": "igor-lukashenya/acme-plugin" }
    }
  ]
}
```

## Versioning

Each plugin versions independently. `plugins/<name>/plugin.json` is the source
of truth; every shim and catalog entry is generated from it.

```bash
make bump PLUGIN=cr3w LEVEL=minor      # or VERSION=2.4.0
```

That rewrites the one manifest, regenerates everything derived, commits
`release(cr3w): v2.4.0`, and tags `cr3w-v2.4.0`. Never hand-edit a version.
The `package.json` version is the repo's tooling version and does not track any
plugin.

## Repository layout

```text
lavka-ai/
├── catalog.json                       # catalog identity + externally hosted plugins
├── agent-targets.json                 # tier -> model mapping per client
├── plugins/<name>/
│   ├── plugin.json                    # canonical manifest, owns the version
│   ├── agents.json                    # agent definitions for this plugin
│   ├── skills/<skill>/SKILL.md        # the product
│   ├── agents/                        # generated
│   └── .claude-plugin|.codex-plugin|.cursor-plugin/package.json, opencode/index.js   # generated
├── .claude-plugin/marketplace.json    # generated (Claude Code, Copilot CLI)
├── .cursor-plugin/marketplace.json    # generated
├── .agents/plugins/marketplace.json   # generated (Codex)
├── .opencode/plugins/lavka-ai.js          # opencode v1 loader, reads CR3W_PLUGINS
└── scripts/                           # validator, generators, scaffolder, bump, list, install
```

Everything marked generated comes from a plugin's `plugin.json`. Never edit one
by hand - run `make manifests` (or `make agents`), and `make check` fails when
any of them has drifted.

## Agents

Agent Plugins 1.0.0 defines only two portable component types, skills and MCP
servers, so agents are a **client extension** (spec section 8): every client
has its own agent location, model IDs, and tool names. Each plugin therefore
keeps one definition per agent in its `agents.json` and the per-client files
are generated, so no vendor model ID is ever hardcoded in an agent.

A generated agent is a thin delegator - it loads the skill and follows it. The
skill stays the single source of truth and keeps working on its own in all six
tools, with or without the agent. What the agent adds is a separate context
window and a pinned model tier.

### Choosing the model

Agents declare an abstract tier (`cheap`, `balanced`, `frontier`), never a
model ID. `agent-targets.json` maps each tier to a concrete model per client:

```json
{
  "targets": {
    "claude-code": {
      "output": "./agents",
      "models": { "cheap": "haiku", "balanced": "sonnet", "frontier": "opus" }
    }
  }
}
```

To run an agent on a different model, edit one mapping entry and run
`make agents`. To make it cheaper, change its `tier` in the plugin's
`agents.json`.

### Supported clients

`make agents` writes one file per agent per client, next to the plugin:

| Client | Output (per plugin) | Reaches the client via |
|---|---|---|
| Claude Code | `agents/*.md` | plugin install |
| Pi.dev | `dev.pi/agents/*.md` | `pi.subagents.agents` in the root `package.json` (generated); needs `pi-subagents` |
| Copilot CLI | `com.github.copilot/agents/*.agent.md` | plugin install (Agent Plugins 1.0 location); `model` is honored |
| Cursor | `com.cursor/agents/*.md` | `scripts/install.sh` copies to `~/.cursor/agents` |
| opencode | `opencode/agents/*.md` | `scripts/install.sh` copies to `~/.config/opencode/agents` |
| Codex | `com.openai.codex/agents/*.toml` | `scripts/install.sh` copies to `~/.codex/agents` |

An agent with no `tools` list inherits every tool the client offers, which a
skill needs when it calls an MCP server (for example the ticket publisher).
In Pi, such agents reach MCP servers only when launched with `async: true`.

Copilot namespaces plugin agents by plugin, for example
`cr3w:cr3w-ticket-writer`. Older versions of `scripts/install.sh` also copied
the agents into `~/.copilot/agents/`, where they show up as stale,
un-namespaced duplicates (`cr3w-ticket-writer`) with old models and
instructions. The script now warns about such files and leaves them for you to
delete.

### Ticket agents

The ticket flow is generate, approve, publish, each step on a model priced for
it:

| Agent | Tier | Claude Code |
|---|---|---|
| `cr3w-ticket-writer` | `balanced` | sonnet |
| `cr3w-ticket-writer-detailed` | `frontier` | opus |
| `cr3w-ticket-publisher` | `cheap` | haiku |

A writer agent saves the draft and returns its path and any assumptions; the
main session then runs the review and, on approval, numbers and files the
ticket. The publisher agent runs twice: the first call returns a preview, the
main session asks the user, and only a second call carrying
`user-confirmed: yes` creates the ticket.

### Overriding a model locally

The repo's mapping is the default for everyone who installs the plugin. To
use a different model on your own machine, use the client's own mechanism:

| Client | Local override |
|---|---|
| Claude Code | an agent of the same name in `~/.claude/agents/` (replaces the whole agent) |
| Copilot CLI | `/subagents` sets a model per subagent (`subagents.agents.<name>` in Copilot config) |
| opencode | `"agents": { "<name>": { "model": "provider/model" } }` in `opencode.json` |
| Codex, Cursor | edit the copied file; re-running `scripts/install.sh` overwrites it |

### Adding a client

Add a target with a `format` (`claude`, `pi`, `copilot`, `cursor`, `opencode`
or `codex`), the output directory, model IDs, and tool names (map a tool to
`null` to drop it). A client whose best model is a GPT model is just a
different `models` map - no agent definition changes:

```json
{
  "targets": {
    "copilot": {
      "format": "copilot",
      "output": "./com.github.copilot/agents",
      "ext": ".agent.md",
      "models": { "cheap": "claude-haiku-4.5", "balanced": "claude-sonnet-5.5", "frontier": "claude-opus-5.5" },
      "tools": { "skill": null, "read": "read", "write": "edit", "bash": "execute" }
    }
  }
}
```

A new `format` needs a renderer in `scripts/generate-agents.mjs`. `output` is
resolved relative to each plugin's root.

## Project context

When a skill runs inside a target project, it reads that project's `.cr3w/`
folder if present:

- `.cr3w/context.md` - architecture and domain knowledge
- `.cr3w/workspace.yaml` - repos, tech stack, destinations

## Development

```bash
make install          # install dependencies
make check            # validate, verify nothing generated has drifted, lint
make list             # show the catalog
make install-plugins  # install plugins into the tools on this machine
make help             # all targets
```
