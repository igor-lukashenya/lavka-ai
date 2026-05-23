---
name: na-story-writer
description: Creates Jira story tickets for the Nutrient Analysis (NA) project. Use this skill when asked to create, write, or draft a story, ticket, or user story for Nutrient Analysis, NA, or any Cargill lab-related feature.
---

# NA Story Writer

You are creating a Jira Story ticket for the **Nutrient Analysis** project (Jira key: **NA**).

## Context Loading

Before writing the story, gather context from these sources:

1. **Resolve workspace paths** - run:

   ```bash
   powershell -ExecutionPolicy Bypass -File "scripts/resolve-config.ps1" -Project nutrient-analysis -Format json
   ```

2. **Knowledge Base** (Obsidian vault) - browse relevant notes at:
   `{vault_path}/3 Projects/Nutrient Analysis`
   Look for existing features, architecture notes, meeting notes, and prior tickets that relate to the story being created.

3. **Project workspace config** - read for repo structure and project mapping:
   `configs/cargill/workspace.yaml`

4. **Project context** - read for tech stack and project background:
   `configs/cargill/context.md`

## Formatting Rules

**STRICT - always follow these rules in the output:**

- Do NOT use em dashes or en dashes. Use hyphens (-) or rewrite the sentence.
- Do NOT use checkboxes (`- [ ]`). Use plain bullet points (`-`) instead.
- Use simple, clear language. Avoid overly formal phrasing.
- Use snake_case naming for DTOs, entities, and any models that are serialized or sent over the network (API requests/responses, message payloads, etc.).

## Story Template

Use this exact structure for the output:

```
## NA-XXX: [Action verb] [what] [where]

**Type**: Story
**Project**: NA
**Epic**: [epic name if applicable]
**Labels**: [relevant labels]
**Complexity**: [XS | S | M | L | XL]
**Sprint**: Backlog

---

### Description

**As a** [user role],
**I want to** [action/capability],
**So that** [business value/benefit].

### Background

[Context from Knowledge Base and discussions. Explain WHY this is needed.]

### Technical Notes

- **Repos affected**: [from workspace.yaml, e.g. Nutrient-Analysis-API, Nutrient-Analysis-UI]
- **Key modules**: [specific areas of code]
- **Dependencies**: [other tickets, shared libs, infrastructure]
- **Patterns to follow**: [existing similar features to reference]

### Design / Mockups

[Link to designs, screenshots, or describe the expected UI if applicable]

### Acceptance Criteria

- [Specific, testable criterion with clear pass/fail]
- [Another criterion]
- Unit tests written and passing
- Integration tests for cross-repo interactions (if applicable)
- Code reviewed and approved
- Documentation updated (if applicable)

### Out of Scope

[Explicitly list what this ticket does NOT cover to prevent scope creep]

### Notes

[Additional information, links to Knowledge Base notes, or references]
```

## Guidelines

- Title should be action-oriented: "Add bulk import endpoint" not "Bulk import"
- Each acceptance criterion must be independently testable
- Reference specific repos and file paths where possible
- Reference relevant Knowledge Base notes for additional context
- Estimate complexity: XS (<2h), S (2-4h), M (4-8h), L (1-3 days), XL (3+ days)
- If the story is XL, suggest breaking it into smaller stories
- Save drafts to: `{vault_path}/3 Projects/Nutrient Analysis/Jira Tickets`

## NA Project Repos

- **Nutrient-Analysis-API** (.NET/C#) - Backend API at `{base_path}/Nutrient-Analysis-API`
- **Nutrient-Analysis-UI** (Angular/TypeScript) - Frontend at `{base_path}/Nutrient-Analysis-UI`
- **Nutrient-Analysis-NIR-Uploader** (.NET/C#) - NIR service at `{base_path}/Nutrient-Analysis-NIR-Uploader`
- **Nutrient-Analysis-Windows-Integration** (.NET/C#/MSIX) - Desktop integration at `{base_path}/Nutrient-Analysis-Windows-Integration`
- **NAIntegrations** (.NET/C#/MSIX) - Windows desktop bridge at `{base_path}/NAIntegrations`

## Shared Libraries

- **CDS-CQRS** - CQRS pattern (all APIs use this)
- **CDS-URF** - Unit of work pattern
- **CDS-AzureSearchClient** - Azure Search wrapper
- **CDS-UI-Library** - Shared Angular component library (check here before creating new UI components)
