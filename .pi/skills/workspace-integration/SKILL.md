---
name: workspace-integration
description: Resolves CR3W workspace configuration for a project. Provides resolved paths, repo structure, Obsidian destinations, and Jira mappings. Use when you need to understand a project's structure, find repo paths, or determine output destinations.
---

# Workspace Integration

Use this skill to resolve workspace configuration for any CR3W project.
It gives you the paths, repos, tech stacks, and output destinations you need.

## Quick Start

### 1. Determine CR3W root

- If `.pi/cr3w/project.json` exists, read `cr3wRoot` from it.
- Otherwise, if you are already running inside CR3W, use the current repo root as `cr3wRoot`.

### 2. Get resolved settings

```bash
powershell -ExecutionPolicy Bypass -File "{cr3wRoot}/scripts/resolve-config.ps1" -Project {project} -Format json
```

Or get a single value:

```bash
powershell -ExecutionPolicy Bypass -File "{cr3wRoot}/scripts/resolve-config.ps1" -Property "paths.obsidian_vault"
```

### 3. Read project workspace config

Prefer:

```
.pi/cr3w/workspace.yaml
```

If you are running inside CR3W itself, use:

```
configs/{project}/workspace.yaml
```

This file contains:
- `project` - project name
- `customer` - optional customer or organization name
- `base_path` - root directory for repos (uses `{project_path}` placeholder)
- `repos` - list of repositories with tech stacks and types
- `destinations` - where outputs go (Obsidian vault, Jira)
- `shared_dependencies` - references to other project configs

### 4. Read project context

Prefer:

```
.pi/cr3w/context.md
```

If you are running inside CR3W itself, use:

```
configs/{project}/context.md
```

This file contains:
- Tech stack overview
- Key patterns and architecture constraints
- Relationships between repos and shared libraries

## Placeholder Resolution

| Placeholder | Resolves From | Example |
|-------------|---------------|---------|
| `{project_path}` | `paths.projects.{project}` | `C:/Cargill/Nutrient Analysis` |
| `{vault_path}` | `paths.obsidian_vault` | `C:/Users/.../Knowledge Base` |
| CR3W root reference | `cr3wRoot` from `.pi/cr3w/project.json` or the current CR3W repo root | `C:/My Projects/cr3w` |
| `{git_author}` | `git.author` | `IgorLukashenya` |

## Available Projects

List projects by checking directories under `configs/` in CR3W:

```bash
ls "{cr3wRoot}/configs"
```

Each directory except `_template` contains a `workspace.yaml` and `context.md`.

## Repo Path Resolution

Full path to a repo:

```
{project_path}/{repo.path}
```

Where `{project_path}` comes from `.local/machine.projects.json` through `resolve-config.ps1`
and `{repo.path}` comes from `workspace.yaml` -> `repos[].path`.

Example (multi-repo): For Nutrient Analysis API:
- project_path: `C:/Cargill/Nutrient Analysis`
- repo path: `Nutrient-Analysis-API`
- full path: `C:/Cargill/Nutrient Analysis/Nutrient-Analysis-API`

## Project Layout Types

CR3W supports two project layouts:

### Multi-repo (default)
Multiple separate git repositories under `base_path`. Each repo has its own `.git`.

```yaml
repos:
  - name: My-API
    path: My-API            # Separate git repo
    tech: [".NET", "C#"]
    type: api
  - name: My-UI
    path: My-UI             # Separate git repo
    tech: ["React", "TypeScript"]
    type: ui
```

### Monorepo
A single git repository containing multiple modules (API, UI, shared libs, etc.).
Set `layout: monorepo` in workspace.yaml and use `modules` to describe sub-paths.

```yaml
layout: monorepo

repos:
  - name: my-project
    path: my-project        # Or "." if base_path IS the repo
    tech: [".NET", "React", "TypeScript"]
    type: monorepo
    modules:
      - name: api
        path: src/Api       # Relative to repo root
        tech: [".NET", "C#"]
        type: api
      - name: ui
        path: src/Web
        tech: ["React", "TypeScript"]
        type: ui
      - name: shared
        path: src/Shared
        tech: [".NET", "C#"]
        type: lib
```

### Monorepo with apps/ directory
A common convention (Nx, Turborepo, custom setups) where applications live under an `apps/`
folder and shared libraries under `libs/` or `packages/`.

Use `apps_dir` to indicate the primary container directory:

```yaml
layout: monorepo

repos:
  - name: my-platform
    path: .
    tech: [".NET", "React", "TypeScript"]
    type: monorepo
    apps_dir: apps                        # Container directory for discoverable apps
    modules:
      - name: web-app
        path: apps/web-app                # Relative to repo root
        tech: ["React", "TypeScript"]
        type: ui
      - name: admin-app
        path: apps/admin-app
        tech: ["React", "TypeScript"]
        type: ui
      - name: api-gateway
        path: apps/api-gateway
        tech: [".NET", "C#"]
        type: api
      - name: worker-service
        path: apps/worker-service
        tech: [".NET", "C#"]
        type: service
      - name: shared-ui
        path: libs/shared-ui              # Libs outside apps/
        tech: ["React", "TypeScript"]
        type: lib
      - name: shared-contracts
        path: libs/shared-contracts
        tech: [".NET", "C#"]
        type: lib
```

Recognized container directories: `apps/`, `packages/`, `libs/`, `services/`, `modules/`.
The `scan-repos.ps1` script auto-detects these and suggests workspace.yaml configuration.

### Monorepo Module Path Resolution

For a module inside a monorepo:

```
{project_path}/{repo.path}/{module.path}
```

Example (flat modules): For brewery-management server module:
- project_path: `C:/My Projects/Angry Armada`
- repo path: `brewery-management-system`
- module path: `server`
- full path: `C:/My Projects/Angry Armada/brewery-management-system/server`

Example (apps/ convention): For a web-app under apps/:
- project_path: `C:/Projects/my-platform`
- repo path: `.`
- module path: `apps/web-app`
- full path: `C:/Projects/my-platform/apps/web-app`

### Detection Heuristic

Scripts auto-detect the layout:
- If `base_path` has `.git` and no child dirs have `.git` -> monorepo
- If child dirs under `base_path` have `.git` -> multi-repo
- The `layout` field in workspace.yaml makes the intent explicit

## Output Destination Resolution

1. Get Obsidian vault path from `resolve-config.ps1`: `paths.obsidian_vault`
2. Get project's Obsidian base from workspace.yaml: `destinations.obsidian.base`
3. Get subfolder from workspace.yaml destinations
4. Combine: `{vault_path}/{obsidian_base}/{subfolder}`

## Knowledge Base Structure Rules

All project folders in Obsidian follow a flat structure:

### Features Folder
- One `.md` file per feature
- Path: `{vault}/{base}/Features/{Feature Name}.md`
- Feature documents include all content: overview, tasks, research links, ADRs
- Tasks are a section inside the feature document, not separate files

### Notes Folder
- Flat structure - all notes directly in `Notes/`
- Path: `{vault}/{base}/Notes/{Note Title}.md`
- Research notes, investigation results, design docs, ADRs all go here as individual notes
- Each note links back to its parent feature via `feature:` frontmatter property
- Use descriptive titles and tags for discoverability

### Folder Layout

```
{vault}/{base}/
├── Features/
│   ├── Alerts.md
│   ├── UI Unit Tests.md
│   └── File Parsing.md
├── Notes/
│   ├── Alert Queue Processing ADR.md
│   ├── UI Unit Tests Performance Research.md
│   └── CSV Delimiter Investigation.md
├── Daily Notes/
├── Weekly Notes/
├── Weekly Status/
├── Meeting Notes/
├── Releases/
└── Jira Tickets/
```

### Note Conventions

- Always include `feature: "[[Feature Name]]"` in frontmatter to link back
- Use `type:` frontmatter (research, investigation, adr, design, note)
- Add broad tags for cross-project discoverability
- Use `[[wikilinks]]` to reference related features or other notes

## Onboarding a New Project

1. Copy the template: `cp -r configs/_template configs/{project-name}`
2. Edit `configs/{project-name}/workspace.yaml` with repos and structure
3. Edit `configs/{project-name}/context.md` with tech stack and background
4. Add a project overlay under `configs/{project-name}/overlay/`
5. Map the real project root in `.local/machine.projects.json`
6. Validate: `powershell -File "{cr3wRoot}/scripts/validate-setup.ps1"`
