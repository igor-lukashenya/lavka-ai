# Jira Story Template

## Prompt

Generate a Jira **Story** ticket for the following:

**Project**: {project} (Jira key: {jira_key})
**Feature**: {feature_description}

## Template

```markdown
## {JIRA_KEY}-XXX: [Action verb] [what] [where]

**Type**: Story
**Project**: {jira_key}
**Epic**: {epic_name} (if applicable)
**Labels**: {labels}
**Complexity**: {XS | S | M | L | XL}
**Sprint**: Backlog

---

### Description

**As a** [user role],
**I want to** [action/capability],
**So that** [business value/benefit].

### Background
[Additional context that helps the developer understand WHY this is needed]

### Technical Notes
- **Repos affected**: [list from workspace.yaml]
- **Key modules**: [specific areas of code]
- **Dependencies**: [other tickets, shared libs, infrastructure]
- **Patterns to follow**: [existing similar features to reference]

### Design / Mockups
[Link to designs, screenshots, or describe the expected UI if applicable]

### Acceptance Criteria
- [ ] [Specific, testable criterion with clear pass/fail]
- [ ] [Another criterion]
- [ ] [Another criterion]
- [ ] Unit tests written and passing
- [ ] Integration tests for cross-repo interactions (if applicable)
- [ ] Code reviewed and approved
- [ ] Documentation updated (if applicable)

### Out of Scope
[Explicitly list what this ticket does NOT cover to prevent scope creep]

### Notes
[Any additional information]
```

## Guidelines
- Title should be action-oriented: "Add bulk import endpoint" not "Bulk import"
- Each acceptance criterion must be independently testable
- Reference specific repos and file paths where possible
- Estimate complexity based on: XS (<2h), S (2-4h), M (4-8h), L (1-3 days), XL (3+ days)
- If the story is XL, suggest breaking it into smaller stories
