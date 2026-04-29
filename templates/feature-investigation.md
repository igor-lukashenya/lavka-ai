# Feature Investigation Template

> **Used by**: `.pi/agents/investigator.md` | `/run investigator`

Investigate how **{feature}** works in the **{project}** project for customer **{customer}**.

## Instructions

1. **Resolve workspace** — run `scripts/resolve-config.ps1 -Project {project} -Format json`
2. **Read workspace config** — `configs/{customer}/workspace.yaml`
3. **Read customer context** — `configs/{customer}/context.md`
4. **Find entry points** — Search for API endpoints, UI routes, service methods
5. **Trace data flow** — Follow: UI → API → service → database
6. **Map dependencies** — Identify shared libraries and cross-repo dependencies
7. **Review tests** — Find related test files and note coverage

## Output Structure

```markdown
# Feature Investigation: {feature}
**Project**: {project}
**Customer**: {customer}
**Date**: {date}
**Repos analyzed**: [list]

## Summary
[2-3 sentences]

## Entry Points
### UI
- Route: `/path`
- Component: `Name` in `repo/path/to/file.ts`

### API
- Endpoint: `METHOD /api/v1/resource`
- Controller: `Name` in `repo/path/to/file.cs`

## Data Flow
1. [Step-by-step trace from user action to database]

## Key Files
| Repo | File | Purpose |
|------|------|---------|

## Shared Dependencies
- [Shared libs used]

## Tests
| Repo | File | What it tests |
|------|------|---------------|

## Observations
- [Noteworthy findings, gaps, inconsistencies]
```

## Save To

`{vault_path}/{obsidian_base}/features/{feature-slug}.md`
