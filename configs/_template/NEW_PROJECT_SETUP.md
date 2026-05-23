# Pi Project Setup Template
# Copy this folder to a new project and customize

## Quick Setup for a New Project

1. Create project folder and repos
2. Copy `.pi/` from this template
3. Edit `AGENTS.md` with project-specific info
4. Add project config to `C:/My Projects/cr3w/configs/{project}/`

## Files to create:

### .pi/settings.json
```json
{
  "sessionDir": ".pi/sessions",
  "defaultProvider": "github-copilot",
  "defaultModel": "claude-opus-4.6",
  "defaultThinkingLevel": "high"
}
```

### .pi/.gitignore
```
sessions/
```

### AGENTS.md (at project root)
```markdown
# {Project Name}

## Project Info
- **Customer:** {customer}
- **Jira:** {url} (project key: {KEY})

## Repos (in this folder)
| Repo | Tech | Purpose |
|------|------|---------|
| {repo-name} | {tech} | {purpose} |

## Architecture
- **Backend pattern:** {cqrs|service-layer} - load skill `{skill-name}`
- **Frontend pattern:** {react|angular} - load skill `{skill-name}`
- **Testing:** {xUnit|Jest|Vitest} - load skill `{skill-name}`
- **Database:** {db}
- **Shared libraries:** {libs}

## Conventions
- {key convention 1}
- {key convention 2}
```

## Project Layout Options

### Multi-repo (separate repos for API, UI, etc.)
This is the default. Each repo is a separate git clone under the project folder.

```
C:/Projects/My-Project/
  My-Project-API/      <- separate .git
  My-Project-UI/       <- separate .git
```

### Monorepo (single repo with flat modules)
Set `layout: monorepo` in workspace.yaml and define modules.

```
C:/Projects/My-Project/
  my-monorepo/         <- single .git
    server/
    client-react/
    shared/
```

### Monorepo with apps/ directory
Common Nx/Turborepo convention where apps live under `apps/` and libs under `libs/`.

```
C:/Projects/My-Project/
  my-platform/         <- single .git
    apps/
      web-app/
      admin-app/
      api-gateway/
    libs/
      shared-ui/
      shared-contracts/
    tools/
```

Use `apps_dir: apps` in workspace.yaml to indicate the container directory.
For monorepos, launch Pi from the repo root (not the project folder) so file references work correctly.

See `configs/_template/workspace.yaml` for all layout examples.
