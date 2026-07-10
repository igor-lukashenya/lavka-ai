---
name: workspace-integration
description: Resolves CR3W workspace configuration for a project. Provides resolved paths, repo structure, Obsidian destinations, and Jira mappings. Use when you need to understand a project's structure, find repo paths, or determine output destinations.
---

# Workspace Integration

Use this skill to resolve workspace configuration for any CR3W project.
It gives you the paths, repos, tech stacks, and output destinations you need.

## Quick Start

Read the project's CR3W config directly from its `.cr3w/` folder in the current
working directory. No special tool is required - these are plain files.

### 1. Read project workspace config

```
.cr3w/workspace.yaml
```

This file contains:

- `project` - project name
- `customer` - optional customer or organization name
- `base_path` - root directory for repos (uses `{project_path}` placeholder)
- `repos` - list of repositories with tech stacks and types
- `destinations` - where outputs go (Obsidian vault, Jira)
- `shared_dependencies` - references to other project configs

### 2. Read project context

```
.cr3w/context.md
```

This file contains:

- Tech stack overview
- Key patterns and architecture constraints
- Relationships between repos and shared libraries

If a `.cr3w/` folder is not present, ask the user for the project name, repo
paths, and output destination before continuing.

## Placeholder Resolution

Machine-specific values come from `.cr3w/workspace.yaml` (for example
`base_path`, `destinations.obsidian.vault`). If a value is not set there, ask
the user.

| Placeholder | Resolves From | Example |
|-------------|---------------|---------|
| `{project_path}` | `base_path` in workspace.yaml (default: current repo root) | `C:/Cargill/Nutrient Analysis` |
| `{vault_path}` | `destinations.obsidian.vault` in workspace.yaml | `C:/Users/.../Knowledge Base` |
| `{git_author}` | `destinations` / project config, or ask the user | `IgorLukashenya` |

## Repo Path Resolution

Full path to a repo:

```
{project_path}/{repo.path}
```

Where `{project_path}` comes from `workspace.yaml` -> `base_path` (defaulting to
the current repo root) and `{repo.path}` comes from `workspace.yaml` ->
`repos[].path`.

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

1. Get the Obsidian vault path from workspace.yaml: `destinations.obsidian.vault`
2. Get the project's Obsidian base from workspace.yaml: `destinations.obsidian.base`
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

## Setting Up a New Project

Create a `.cr3w/` folder at the project root with two files:

1. `.cr3w/workspace.yaml` - project name, `base_path`, `repos` (name, path,
   tech, type), and `destinations` (Obsidian vault/base, task management).
2. `.cr3w/context.md` - tech stack, architecture patterns, and repo
   relationships.

Populate them by scanning the directory structure and asking the user about
anything that cannot be inferred.
