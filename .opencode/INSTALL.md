# Installing CR3W for OpenCode

## Prerequisites

- [OpenCode.ai](https://opencode.ai) installed

## Installation

Add CR3W to the `plugin` array in your `opencode.json` (global at
`~/.config/opencode/opencode.json`, or project-level):

```json
{
  "plugin": ["@cr3w/toolkit@git+https://github.com/igor-lukashenya/cr3w.git"]
}
```

Restart OpenCode. The plugin installs through OpenCode's plugin manager,
registers the CR3W skills directory, and bootstraps the `using-cr3w` skill.

Verify by asking: "What CR3W skills do you have?"

OpenCode installs plugins independently of other tools. If you also use Claude
Code, Codex, Cursor, or Copilot CLI, install CR3W separately for each one.

## Usage

Use OpenCode's native `skill` tool:

```text
use skill tool to list skills
use skill tool to load cqrs-dotnet
```

## Updating

OpenCode resolves the plugin from a git-backed package spec, which some OpenCode
and Bun versions pin in a lockfile or cache. If a new CR3W commit does not show
up after restart, clear OpenCode's package cache or reinstall the plugin.

To pin a specific version (tag):

```json
{
  "plugin": ["@cr3w/toolkit@git+https://github.com/igor-lukashenya/cr3w.git#v2.1.0"]
}
```

## Troubleshooting

### Plugin not loading

1. Check logs: `opencode run --print-logs "hello" 2>&1 | grep -i cr3w`
2. Verify the plugin line in your `opencode.json`.
3. Make sure you are running a recent version of OpenCode.

### Windows install issues

Some Windows OpenCode builds have trouble with `git+https` plugin specs (Bun not
finding `git.exe`, cache path issues). If OpenCode cannot install the plugin,
install it with system npm and point OpenCode at the local package:

```powershell
npm install "@cr3w/toolkit@git+https://github.com/igor-lukashenya/cr3w.git" --prefix "$HOME\.config\opencode"
```

Then reference the installed package in `opencode.json`:

```json
{
  "plugin": ["~/.config/opencode/node_modules/@cr3w/toolkit"]
}
```

### Skills not found

1. Use the `skill` tool to list what OpenCode discovered.
2. Confirm the plugin is loading (see above) — the plugin registers the skills
   directory via its `config` hook.
