# Architecture Design Template

> **Used by**: `.pi/agents/designer.md` | `/run designer`

Design **{feature}** for the **{project}** project, customer **{customer}**.

## Requirements

{requirements}

## Instructions

1. **Resolve workspace** — run `scripts/resolve-config.ps1 -Project {project} -Format json`
2. **Read workspace config** — `configs/{customer}/workspace.yaml`
3. **Read customer context** — `configs/{customer}/context.md`
4. **Explore existing architecture** — understand current patterns before proposing new ones
5. **Design the solution** — follow existing conventions
6. **Break it down** — identify changes per repo
7. **Create diagrams** — use mermaid for sequence and component diagrams

## Output Structure

````markdown
# Architecture: {feature}
**Project**: {project}
**Customer**: {customer}
**Date**: {date}
**Status**: Draft

## Overview
[What, why, and how]

## Architecture Diagram
```mermaid
graph TD
    A[UI] --> B[API]
    B --> C[Handler]
    C --> D[Database]
```

## Changes Per Repo

### {Repo}
**New/Modified files:**
- `path/to/file` — description

**New endpoints / routes:**
| Method | Path | Purpose |
|--------|------|---------|

## Data Model
[Schema changes]

## Sequence Diagram
```mermaid
sequenceDiagram
    User->>UI: Action
    UI->>API: Request
    API->>DB: Query
    DB-->>API: Result
    API-->>UI: Response
```

## Security & Permissions
[Auth, roles, access rules]

## Open Questions
- [ ] [Decision needed]

## Implementation Order
1. [Data model]
2. [Backend]
3. [Frontend]
````

## Save To

`{vault_path}/{obsidian_base}/architecture/{feature-slug}.md`
