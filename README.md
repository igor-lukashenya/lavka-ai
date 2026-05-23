# CR3W

CR3W is read as crew.
It is the source-of-truth repo for your shared Pi crew.

It lets you:
- keep shared agents, chains, and skills in one repo
- launch Pi from the real project root so sessions stay project-scoped
- add project-specific overlays without forking the whole setup
- restore a new machine with a clone plus one bootstrap command

## Recommended Workflow

### Daily work
- Edit shared crew in `cr3w/.pi/`
- Edit project-specific overrides in `cr3w/configs/<project>/overlay/`
- Run Pi from the real project root, for example:
  - `C:/Cargill/Nutrient Analysis`
  - `C:/Cargill/Galleon`
  - `C:/Cargill/Dairy Enteligen`
  - `C:/Cargill/CDS`

### Why
This keeps:
- `/resume` scoped to the current project
- file search and relative paths correct
- project `AGENTS.md` and `.pi/settings.json` active
- shared crew available everywhere through the user runtime

## Runtime Architecture

### Source-of-truth in this repo
- `./.pi/agents/` - shared agents
- `./.pi/chains/` - shared saved workflows
- `./.pi/skills/` - shared skills
- `./configs/global/` - global AGENTS and shared Pi settings
- `./configs/<project>/overlay/` - project-specific runtime files
- `./configs/<project>/context.md` - deeper project context
- `./configs/<project>/workspace.yaml` - project workspace metadata

### Generated runtime on each machine
- `~/.pi/agent/AGENTS.md`
- `~/.pi/agent/settings.json`
- `~/.pi/agent/agents/` -> junction or copied fallback from `cr3w/.pi/agents/`
- `~/.pi/agent/chains/` -> junction or copied fallback from `cr3w/.pi/chains/`
- `~/.pi/agent/skills/` -> junction or copied fallback from `cr3w/.pi/skills/`

### Generated runtime per project
For each mapped project root, CR3W syncs:
- `AGENTS.md`
- `.pi/settings.json`
- `.pi/cr3w/context.md`
- `.pi/cr3w/workspace.yaml`
- `.pi/cr3w/project.json`
- `.pi/cr3w.manifest.json`

Project session files stay local in the real project root under `.pi/sessions/`.

## Portable Local Configuration

Machine-specific data is stored in `./.local/` and is gitignored.

### `.local/machine.projects.json`
Maps CR3W project keys to real project roots on the current machine.

Example:
```json
{
  "projects": {
    "nutrient-analysis": "C:/Cargill/Nutrient Analysis",
    "galleon": "C:/Cargill/Galleon",
    "dairy-enteligen": "C:/Cargill/Dairy Enteligen",
    "cds-shared": "C:/Cargill/CDS"
  }
}
```

### `.local/user.settings.local.json`
Holds CR3W machine-specific values used by workspace and reporting scripts.

Example:
```json
{
  "paths": {
    "obsidian_vault": "C:/Users/YourName/Documents/Knowledge Base"
  },
  "git": {
    "author": "YourName"
  }
}
```

### `.local/pi.settings.local.json`
Optional machine-specific Pi settings that merge into generated `~/.pi/agent/settings.json`.

Example:
```json
{
  "theme": "dark"
}
```

## Bootstrap and Sync

### First-time setup on a machine
```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-bootstrap.ps1
```

What it does:
1. seeds missing `.local/*.json` from tracked templates
2. generates `~/.pi/agent/AGENTS.md`
3. generates `~/.pi/agent/settings.json`
4. creates junctions for shared agents, chains, and skills, with copy fallback
5. syncs project overlays into mapped project roots

### Sync only project overlays
```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-sync-projects.ps1
```

### Dry run
```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-bootstrap.ps1 -WhatIf
powershell -ExecutionPolicy Bypass -File scripts/pi-sync-projects.ps1 -WhatIf
```

### Inspect runtime state
```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-doctor.ps1
powershell -ExecutionPolicy Bypass -File scripts/validate-setup.ps1
```

## Project Overlays

Project overlays are intentionally small.

Use them for:
- project `AGENTS.md`
- project `.pi/settings.json`
- project-only agents, chains, or skills
- project-specific constraints and warnings

Do not put shared crew into project overlays unless that project truly needs a different version.

## Deep Project Context

Each synced project receives:
- `.pi/cr3w/context.md`
- `.pi/cr3w/workspace.yaml`

This means the real project root can stay self-contained at runtime without hardcoding the CR3W path inside generated project files.

## Restore on a New Machine

1. clone CR3W anywhere
2. run `scripts/pi-bootstrap.ps1`
3. edit `.local/machine.projects.json`
4. edit `.local/user.settings.local.json`
5. optionally edit `.local/pi.settings.local.json`
6. rerun `scripts/pi-bootstrap.ps1`

Missing projects on that machine are fine. Only mapped projects are synced.

## Convenience Launcher

Load `scripts/pi-projects.ps1` in your PowerShell profile:

```powershell
. "C:/My Projects/cr3w/scripts/pi-projects.ps1"
```

Available helpers:
- `pi-project <key>`
- `pi-na`
- `pi-gal`
- `pi-de`
- `pi-cds`
- `pi-cr3w`
- `pi-list`

## Local Runtime Rule

Machine-specific CR3W data now lives in `.local/`.
Use:
- `.local/machine.projects.json`
- `.local/user.settings.local.json`
- optional `.local/pi.settings.local.json`
