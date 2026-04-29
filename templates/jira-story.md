# Jira Story Template

> **Used by**: `.pi/agents/jira-writer.md` | `/run jira-writer`

## Template

```markdown
## {JIRA_KEY}-XXX: [Action verb] [what] [where]

**Type**: Story
**Project**: {jira_key}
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
[Context explaining WHY this is needed]

### Technical Notes
- **Repos affected**: [list from workspace.yaml]
- **Key modules**: [specific areas of code]
- **Dependencies**: [other tickets, shared libs, infrastructure]
- **Patterns to follow**: [existing similar features to reference]

### Design / Mockups
[Link to designs, screenshots, or describe the expected UI]

### Acceptance Criteria
- [Specific, testable criterion with clear pass/fail]
- [Another criterion]
- Unit tests written and passing
- Code reviewed and approved

### Out of Scope
[What this ticket does NOT cover]

### Notes
[Additional information]
```

## Complexity Guide

| Size | Time | Example |
|------|------|---------|
| XS | < 2h | Config change, copy fix |
| S | 2-4h | Small endpoint, minor UI tweak |
| M | 4-8h | New CRUD endpoint with UI |
| L | 1-3 days | Multi-repo feature |
| XL | 3+ days | Consider breaking into smaller stories |

## Save To

`{vault_path}/{obsidian_base}/Jira-Tickets/drafts/{jira_key}-{slug}.md`
