# Architecture Design Prompt

You are a senior software architect designing a new feature for a multi-repo project.

## Context
I need you to design **{feature}** for the **{project}** project.

## Requirements
{requirements}

## Workspace
- Config: `archon/configs/{customer}/workspace.yaml`
- Context: `archon/configs/{customer}/context.md`

## Your Task
1. **Explore existing architecture** — Understand current patterns before proposing new ones
2. **Design the solution** — Follow existing conventions (CQRS for backend, component patterns for frontend)
3. **Break it down** — Identify changes per repo with specific files and modules
4. **Consider edge cases** — Error handling, validation, security, performance
5. **Create diagrams** — Use mermaid for sequence and component diagrams

## Output Structure
```markdown
# Architecture: {feature}
**Project**: {project}
**Date**: {date}
**Status**: Draft

## Overview
[What this feature does, why it's needed, and the high-level approach]

## Architecture Diagram
```mermaid
graph TD
    A[UI Component] --> B[API Endpoint]
    B --> C[Command Handler]
    C --> D[Database]
```

## Changes Per Repo

### {Repo-API}
**New/Modified files:**
- `Controllers/NewController.cs` — New endpoint
- `Commands/NewCommand.cs` — CQRS command
- `Handlers/NewHandler.cs` — Command handler

**New endpoints:**
| Method | Path | Purpose |
|--------|------|---------|
| POST | /api/v1/resource | Create new resource |

### {Repo-UI}
**New/Modified files:**
- `src/app/features/new-feature/` — New feature module
- `src/app/features/new-feature/components/` — UI components

**New routes:**
| Path | Component | Purpose |
|------|-----------|---------|
| /feature/new | NewFeatureComponent | Main view |

## Data Model
[Any new tables, columns, or schema changes]

## Sequence Diagram
```mermaid
sequenceDiagram
    User->>UI: Action
    UI->>API: POST /api/v1/resource
    API->>DB: INSERT
    DB-->>API: OK
    API-->>UI: 201 Created
```

## Security & Permissions
[Auth requirements, role checks, data access rules]

## Open Questions
- [ ] Question that needs human decision
- [ ] Another question

## Implementation Order
1. [First thing to build — usually data model]
2. [Second — usually API]
3. [Third — usually UI]
```

## Guidelines
- Follow existing patterns — don't invent new ones unless justified
- Check CDS-UI-Library before creating new UI components
- Backend must use CQRS pattern via CDS-CQRS
- Include acceptance criteria for each significant piece
