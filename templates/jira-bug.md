# Jira Bug Template

> **Used by**: `.pi/agents/jira-writer.md` | `/run jira-writer`

## Template

```markdown
## {JIRA_KEY}-XXX: [BUG] [What is broken] in [where]

**Type**: Bug
**Project**: {jira_key}
**Priority**: [Critical | High | Medium | Low]
**Labels**: bug, [additional labels]
**Environment**: [Dev | Test | Stage | Prod]

---

### Description
**Current behavior**: [What happens now]
**Expected behavior**: [What should happen]

### Steps to Reproduce
1. [Precise step 1]
2. [Precise step 2]
3. [Observe: specific incorrect behavior]

### Evidence
[Screenshots, error messages, log snippets, HTTP responses]

### Technical Analysis
- **Likely cause**: [Analysis of why this happens]
- **Repos affected**: [list from workspace.yaml]
- **Key files**: [specific files where the bug likely lives]

### Impact
- **Users affected**: [All / specific role / specific tenant]
- **Frequency**: [Always / intermittent / specific conditions]
- **Workaround**: [Exists / none]

### Acceptance Criteria
- Bug is fixed and verified
- Root cause documented
- Regression test added
- No side effects on related functionality
- Code reviewed and approved

### Notes
[Additional context]
```

## Priority Guide

| Priority | When |
|----------|------|
| Critical | System down, data loss, security breach |
| High | Major feature broken, no workaround |
| Medium | Feature degraded, workaround exists |
| Low | Cosmetic, minor inconvenience |

## Save To

`{vault_path}/{obsidian_base}/Jira-Tickets/drafts/{jira_key}-{slug}.md`
