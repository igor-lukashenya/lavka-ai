---
name: workspace-integration
description: Resolves Archon workspace configuration for a project. Provides resolved paths, repo structure, Obsidian destinations, and Jira mappings. Use when you need to understand a project's structure, find repo paths, or determine output destinations.
---

# Workspace Integration

Use this skill to resolve workspace configuration for any Archon project.
It gives you the paths, repos, tech stacks, and output destinations you need.

## Quick Start

### 1. Get resolved settings

```bash
powershell -ExecutionPolicy Bypass -File "scripts/resolve-config.ps1" -Project {project} -Format json
```

Or get a single value:

```bash
powershell -ExecutionPolicy Bypass -File "scripts/resolve-config.ps1" -Property "paths.obsidian_vault"
```

### 2. Read project workspace config

```
configs/{project}/workspace.yaml
```

This file contains:
- `project` — project name
- `customer` — optional customer/organization name
- `base_path` — root directory for repos (uses `{project_path}` placeholder)
- `repos` — list of repositories with tech stacks and types
- `destinations` — where outputs go (Obsidian vault, Jira)
- `shared_dependencies` — references to other project configs

### 3. Read project context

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
| `{project_path}` | `paths.projects.{project}` | `C:\Cargill` |
| `{vault_path}` | `paths.obsidian_vault` | `C:\Users\...\Knowledge Base` |
| `{archon_path}` | Auto-detected from repo root | `C:\My Projects\archon` |
| `{git_author}` | `git.author` | `IgorLukashenya` |

## Available Projects

List projects by checking directories under `configs/`:

```bash
ls configs/
```

Each directory (except `_template` and deprecated customer dirs) contains a `workspace.yaml` and `context.md`.

## Repo Path Resolution

Full path to a repo:

```
{project_path}/{repo.path}
```

Where `{project_path}` comes from `settings.local.yaml` → `paths.projects.{project}`
and `{repo.path}` comes from `workspace.yaml` → `repos[].path`.

Example: For nutrient-analysis API:
- project_path: `C:\Cargill` (from settings.local.yaml)
- repo path: `Nutrient-Analysis-API` (from workspace.yaml)
- full path: `C:\Cargill\Nutrient-Analysis-API`

## Output Destination Resolution

1. Get Obsidian vault path: `paths.obsidian_vault`
2. Get project's Obsidian base from workspace.yaml: `destinations.obsidian.base`
3. Get subfolder from workspace.yaml destinations
4. Combine: `{vault_path}/{obsidian_base}/{subfolder}`

## Onboarding a New Project

1. Copy the template: `cp -r configs/_template configs/{project-name}`
2. Edit `configs/{project-name}/workspace.yaml` with repos and structure
3. Edit `configs/{project-name}/context.md` with tech stack and background
4. Add to `settings.local.yaml`:
   ```yaml
   paths:
     projects:
       project-name: "C:\\path\\to\\repos"
   ```
5. Add to `settings.yaml` (tracked):
   ```yaml
   paths:
     projects:
       project-name: ""
   ```
6. Validate: `powershell -File scripts/validate-setup.ps1`
