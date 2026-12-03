# Installing Lavka plugins for OpenCode

On OpenCode v2, skip this guide and install one plugin at a time:

```bash
opencode plugin add 'github:igor-lukashenya/lavka-ai::path:plugins/cr3w'
```

The rest of this guide covers the v1 git-backed loader.

## Prerequisites

- [OpenCode.ai](https://opencode.ai) installed

## Installation

Add the cr3w loader to the `plugin` array in your `opencode.json` (global at
`~/.config/opencode/opencode.json`, or project-level):

```json
{
  "plugin": ["@lavka-ai/toolkit@git+https://github.com/igor-lukashenya/lavka-ai.git"]
}
```

Restart OpenCode. The loader registers the skills of the selected plugins and
injects their bootstrap skills into the first message of the session.

Verify by asking: "What cr3w skills do you have?"

## Choosing which plugins load

OpenCode installs this repo as a single git-backed package, so it cannot pick
one plugin out of the marketplace the way Claude Code or Cursor can. The loader
handles that with the `CR3W_PLUGINS` environment variable:

| Value | Loads |
|-------|-------|
| unset | `cr3w` only (the general-purpose toolkit) |
| `cr3w,nutrient-analysis` | those two plugins |
| `*` | every plugin in the repo |

```bash
CR3W_PLUGINS=cr3w,nutrient-analysis opencode
```

Set it per project rather than globally, so a project-specific plugin stays out
of unrelated sessions. A name that is not a plugin in the repo is skipped with
a warning.

OpenCode installs plugins independently of other tools. If you also use Claude
Code, Codex, Cursor, or Copilot CLI, install from the marketplace separately
for each one.

## Usage

Use OpenCode's native `skill` tool:

```text
use skill tool to list skills
use skill tool to load cqrs-dotnet
```

## Updating

OpenCode resolves the plugin from a git-backed package spec, which some
OpenCode and Bun versions pin in a lockfile or cache. If a new commit does not
show up after restart, clear OpenCode's package cache or reinstall the plugin.

To pin a specific version, use a tag. Plugins version independently, so the
tags are per plugin (`cr3w-v2.3.0`, `nutrient-analysis-v0.1.0`) and pinning one
pins the whole package to that commit:

```json
{
  "plugin": ["@lavka-ai/toolkit@git+https://github.com/igor-lukashenya/lavka-ai.git#cr3w-v2.3.0"]
}
```

## Troubleshooting

### Plugin not loading

1. Check logs: `opencode run --print-logs "hello" 2>&1 | grep -i cr3w`
2. Verify the plugin line in your `opencode.json`.
3. Make sure you are running a recent version of OpenCode.

### Windows install issues

Some Windows OpenCode builds have trouble with `git+https` plugin specs (Bun
not finding `git.exe`, cache path issues). If OpenCode cannot install the
plugin, install it with system npm and point OpenCode at the local package:

```powershell
npm install "@lavka-ai/toolkit@git+https://github.com/igor-lukashenya/lavka-ai.git" --prefix "$HOME\.config\opencode"
```

Then reference the installed package in `opencode.json`:

```json
{
  "plugin": ["~/.config/opencode/node_modules/@lavka-ai/toolkit"]
}
```

### Skills not found

1. Use the `skill` tool to list what OpenCode discovered.
2. Confirm the plugin is loading (see above) - the loader registers each
   selected plugin's skills directory via its `config` hook.
3. Check `CR3W_PLUGINS` actually names the plugin you expect.
