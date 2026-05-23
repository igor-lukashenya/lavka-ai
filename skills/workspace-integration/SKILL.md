---
name: workspace-integration
description: Resolves CR3W workspace configuration for a project. Provides resolved paths, repo structure, Obsidian destinations, and Jira mappings. Use when you need to understand a project's structure, find repo paths, or determine output destinations.
---

# Workspace Integration

Use this skill to resolve workspace configuration for any CR3W project.
It gives you the paths, repos, tech stacks, and output destinations you need.

## Quick Start

### 1. Get project config using the cr3w_resolve tool

```
Use cr3w_resolve with action "project"
```

This returns the current project's config paths and whether it has CR3W config.

### 2. Get machine settings

```
Use cr3w_resolve with action "machine"
```

This returns machine-level settings from `~/.pi/agent/cr3w.json`:

- `obsidianVault` - Obsidian vault path
- `gitAuthor` - Git author for log filtering
- `projects` - map of project names to filesystem paths

### 3. Read project workspace config

```
.pi/cr3w/workspace.yaml
```

This file contains:

- `project` - project name
- `customer` - optional customer or organization name
- `base_path` - root directory for repos (uses `{project_path}` placeholder)
- `repos` - list of repositories with tech stacks and types
- `destinations` - where outputs go (Obsidian vault, Jira)
- `shared_dependencies` - references to other project configs

### 4. Read project context

```
.pi/cr3w/context.md
```

This file contains:

- Tech stack overview
- Key patterns and architecture constraints
- Relationships between repos and shared libraries

## Placeholder Resolution

| Placeholder | Resolves From | Example |
|-------------|---------------|---------|
| `{project_path}` | `projects.{project}` in cr3w.json | `C:/Cargill/Nutrient Analysis` |
| `{vault_path}` | `obsidianVault` in cr3w.json | `C:/Users/.../Knowledge Base` |
| `{git_author}` | `gitAuthor` in cr3w.json | `IgorLukashenya` |

## Repo Path Resolution

Full path to a repo:

```
{project_path}/{repo.path}
```

Where `{project_path}` comes from machine config (`~/.pi/agent/cr3w.json` -> `projects.{name}`)
and `{repo.path}` comes from `workspace.yaml` -> `repos[].path`.

## Project Layout Types

### Multi-repo (default)

Multiple separate git repositories under `base_path`.

```yaml
repos:
  - name: My-API
    path: My-API
    tech: [".NET", "C#"]
    type: api
  - name: My-UI
    path: My-UI
    tech: ["React", "TypeScript"]
    type: ui
```

### Monorepo

A single git repository with multiple modules.

```yaml
layout: monorepo
repos:
  - name: my-project
    path: .
    tech: [".NET", "React"]
    type: monorepo
    modules:
      - name: api
        path: src/Api
        tech: [".NET", "C#"]
        type: api
      - name: ui
        path: src/Web
        tech: ["React", "TypeScript"]
        type: ui
```

## Output Destination Resolution

1. Get Obsidian vault path from machine config: `obsidianVault`
2. Get project's Obsidian base from workspace.yaml: `destinations.obsidian.base`
3. Combine: `{vault_path}/{obsidian_base}/{subfolder}`

## Knowledge Base Structure

```
{vault}/{base}/
  Features/           # One .md per feature
  Notes/              # Research, investigation, design docs
  Daily Notes/
  Weekly Notes/
  Weekly Status/      # Weekly reports go here
  Releases/
  Jira Tickets/
```

## Onboarding a New Project

Run `/cr3w:onboard` from the project root. This will:

1. Scan the directory structure
2. Ask questions about the project
3. Generate `.pi/cr3w/workspace.yaml` and `.pi/cr3w/context.md`
4. Generate `AGENTS.md` at the project root
5. Register the project in `~/.pi/agent/cr3w.json`

For quick setup without questions, use `/cr3w:init`.
