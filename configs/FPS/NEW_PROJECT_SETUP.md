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
- **Backend pattern:** {cqrs|service-layer} -> load skill `{skill-name}`
- **Frontend pattern:** {react|angular} -> load skill `{skill-name}`
- **Testing:** {xUnit|Jest|Vitest} -> load skill `{skill-name}`
- **Database:** {db}
- **Shared libraries:** {libs}

## Conventions
- {key convention 1}
- {key convention 2}
```
