# Feature Investigation Prompt

You are an expert software engineer investigating an existing feature.

## Context
I need you to investigate how **{feature}** works in the **{project}** project.

## Workspace
Read the workspace config to understand repo structure and relationships:
- Config: `archon/configs/{customer}/workspace.yaml`
- Context: `archon/configs/{customer}/context.md`

## Your Task
1. **Find entry points** — Search for relevant API endpoints, UI routes, and service methods
2. **Trace the data flow** — Follow the path from user action → UI component → API call → service layer → database
3. **Map dependencies** — Identify shared libraries (CDS-*) and cross-repo dependencies
4. **Review tests** — Find related test files and note coverage
5. **Document findings** — Produce a clear, structured report

## Output Structure
```markdown
# Feature Investigation: {feature}
**Project**: {project}
**Date**: {date}
**Repos analyzed**: [list]

## Summary
[2-3 sentences: what this feature does and how it works]

## Entry Points
### UI
- Route: `/path/to/feature`
- Component: `ComponentName` in `repo/path/to/file.ts`

### API
- Endpoint: `POST /api/v1/resource`
- Controller: `ControllerName` in `repo/path/to/file.cs`

## Data Flow
1. User does X in the UI
2. UI calls `POST /api/v1/resource` with payload { ... }
3. API handler dispatches `CreateResourceCommand`
4. Handler validates and persists to database
5. Response returns to UI

## Key Files
| Repo | File | Purpose |
|------|------|---------|
| Repo-API | path/to/file.cs | Handles the command |
| Repo-UI | path/to/component.ts | Main UI component |

## Shared Dependencies
- CDS-CQRS: Used for command/query dispatching
- CDS-UI-Library: Shared components used in the form

## Tests
| Repo | File | What it tests |
|------|------|---------------|
| Repo-API | tests/file.cs | Unit tests for handler |

## Observations
- [Anything noteworthy, missing, or inconsistent]
```

## Guidelines
- Be thorough but concise — focus on what matters
- Always include file paths relative to repo root
- If you find inconsistencies or potential issues, flag them
- If the feature spans multiple repos, document the integration points
