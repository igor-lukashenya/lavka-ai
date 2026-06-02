# Setup Guide

How to set up CR3W on a new machine.

## Prerequisites

- [Pi](https://pi.dev) installed (`npm install -g @earendil-works/pi-coding-agent`)
- Git installed
- A terminal that supports Pi (Windows Terminal, iTerm2, Kitty, etc.)

## Install CR3W

### From git (recommended)

```bash
pi install git:github.com/igor-lukashenya/cr3w
```

### From local path (for development)

```bash
pi install /path/to/cr3w
```

### Verify installation

```bash
pi list
```

You should see cr3w in the package list.

## Enable CR3W Agents for pi-subagents

`pi-subagents` discovers agents from `~/.pi/agent/agents/` and chains from `~/.pi/agent/chains/`. Create symlinks so it finds CR3W's agents and chains:

**macOS / Linux:**
```bash
mkdir -p ~/.pi/agent/agents ~/.pi/agent/chains
ln -s ~/.pi/agent/git/github.com/igor-lukashenya/cr3w/agents ~/.pi/agent/agents/cr3w
ln -s ~/.pi/agent/git/github.com/igor-lukashenya/cr3w/chains ~/.pi/agent/chains/cr3w
```

**Windows (run as admin or with developer mode enabled):**
```cmd
mklink /J "%USERPROFILE%\.pi\agent\agents\cr3w" "%USERPROFILE%\.pi\agent\git\github.com\igor-lukashenya\cr3w\agents"
mklink /J "%USERPROFILE%\.pi\agent\chains\cr3w" "%USERPROFILE%\.pi\agent\git\github.com\igor-lukashenya\cr3w\chains"
```

This is a one-time step. After this, `/run-chain scout-and-ticket` and all CR3W agents work with `pi-subagents` natively.

## First-Time Machine Setup

When you first install CR3W on a new machine, the machine config file (`~/.pi/agent/cr3w.json`) won't exist yet. It gets created automatically when you run `/cr3w:onboard` for the first time.

You can also create it manually:

```json
{
  "obsidianVault": "/path/to/your/obsidian/vault",
  "gitAuthor": "YourGitUsername",
  "projects": {}
}
```

## Onboard a Project

```bash
cd /path/to/my-project
pi
```

Then in Pi:

```
/cr3w:onboard
```

This will:

1. Scan the project directory
2. Ask you a few questions (project name, customer, Jira key, etc.)
3. Generate `.pi/cr3w/workspace.yaml`, `.pi/cr3w/context.md`, `AGENTS.md`
4. Register the project in `~/.pi/agent/cr3w.json`

For quick setup without questions:

```
/cr3w:init
```

## Verify Setup

```
/cr3w:doctor
```

## Updating CR3W

```bash
pi update
```

Or to update only cr3w:

```bash
pi update /path/to/cr3w
```

## For Team Members

Once a project is onboarded, commit the `.pi/cr3w/` directory and `AGENTS.md` to the project repo. New team members just need to install CR3W and the project config is already there.

```bash
# New team member
pi install git:github.com/igor-lukashenya/cr3w
git clone <project-repo>
cd <project>
# Ready to use /research, /implement, /weekly-report, etc.
```
