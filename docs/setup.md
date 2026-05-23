# Setup Guide

How to set up CR3W on a new machine.
CR3W is read as crew.

## Goal

Use CR3W as the source-of-truth for your shared Pi crew, but launch Pi from the real project root for day-to-day work.

## Prerequisites

- Git
- PowerShell
- Pi
- At least one configured model/provider in Pi

## Step 1 - Clone CR3W

```powershell
git clone <repo-url> "C:/My Projects/cr3w"
cd "C:/My Projects/cr3w"
```

The path can change. CR3W scripts resolve the repo root dynamically.

## Step 2 - Bootstrap the runtime

```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-bootstrap.ps1
```

This seeds missing local config files from tracked templates and generates the shared Pi runtime under `~/.pi/agent/`.

## Step 3 - Fill in local machine config

Edit:
- `.local/machine.projects.json`
- `.local/user.settings.local.json`
- optionally `.local/pi.settings.local.json`

### Example `.local/machine.projects.json`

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

### Example `.local/user.settings.local.json`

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

### Optional `.local/pi.settings.local.json`

```json
{
  "theme": "dark"
}
```

## Step 4 - Re-run bootstrap

```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-bootstrap.ps1
```

This now syncs project overlays into the mapped project roots.

## Step 5 - Validate

```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-doctor.ps1
powershell -ExecutionPolicy Bypass -File scripts/validate-setup.ps1
```

## Step 6 - Launch Pi from the real project root

Examples:

```powershell
cd "C:/Cargill/Nutrient Analysis"
pi

cd "C:/Cargill/Galleon"
pi
```

Do not use CR3W as the default cwd for project coding sessions unless you are explicitly maintaining the crew itself.

## How the runtime is layered

### Global shared runtime
Generated in `~/.pi/agent/` from:
- `configs/global/AGENTS.md`
- `configs/global/settings.shared.json`
- `.pi/agents/`
- `.pi/chains/`
- `.pi/skills/`

### Project runtime
Generated in each mapped project root from:
- `configs/<project>/overlay/`
- `configs/<project>/context.md`
- `configs/<project>/workspace.yaml`

This gives each project:
- project-local sessions
- project `AGENTS.md`
- project `.pi/settings.json`
- local copies of deeper CR3W context in `.pi/cr3w/`

## Updating the setup later

### Shared crew changed
```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-bootstrap.ps1
```

### Only one project's overlay changed
```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-sync-projects.ps1 -Project nutrient-analysis
```

### Dry run
```powershell
powershell -ExecutionPolicy Bypass -File scripts/pi-bootstrap.ps1 -WhatIf
```

## Project path differences across machines

This is supported by design.

Your work machine and home machine can map different subsets of projects. Missing projects are skipped. The source-of-truth stays in CR3W, while `.local/machine.projects.json` decides which real project roots exist on the current machine.

## Local settings rule

Use `.local/*.json` for machine-specific CR3W and Pi runtime data.
