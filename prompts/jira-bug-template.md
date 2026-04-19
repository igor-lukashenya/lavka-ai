# Jira Bug Template

## Prompt

Generate a Jira **Bug** ticket for the following:

**Project**: {project} (Jira key: {jira_key})
**Bug**: {bug_description}

## Template

```markdown
## {JIRA_KEY}-XXX: [BUG] [What is broken] in [where]

**Type**: Bug
**Project**: {jira_key}
**Priority**: {Critical | High | Medium | Low}
**Labels**: bug, {additional_labels}
**Affects Version**: {version}
**Environment**: {Dev | Test | Stage | Prod}

---

### Description

**Current behavior**:
[What happens now — be specific]

**Expected behavior**:
[What should happen instead]

### Steps to Reproduce
1. [Precise step 1]
2. [Precise step 2]
3. [Observe: specific incorrect behavior]

### Evidence
[Screenshots, error messages, log snippets, HTTP responses]

### Technical Analysis
- **Likely cause**: [Your analysis of why this happens]
- **Repos affected**: [list from workspace.yaml]
- **Key files**: [specific files where the bug likely lives]
- **Related code**: [link to or quote the problematic code]

### Impact
- **Users affected**: [All users / specific role / specific tenant]
- **Frequency**: [Always / intermittent / under specific conditions]
- **Workaround**: [Exists / none]

### Acceptance Criteria
- [ ] Bug is fixed and verified in {environment}
- [ ] Root cause documented in ticket comments
- [ ] Regression test added to prevent recurrence
- [ ] No side effects on related functionality
- [ ] Code reviewed and approved

### Notes
[Any additional context]
```

## Guidelines
- Title must clearly state what is broken and where
- Always include steps to reproduce — if you can't reproduce, note that
- Priority: Critical = system down, High = major feature broken, Medium = degraded experience, Low = cosmetic
- Include technical analysis to speed up the fix
