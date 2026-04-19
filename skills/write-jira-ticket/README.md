# Skill: Write Jira Ticket

## Purpose
Generate well-structured Jira tickets (stories, bugs, tasks) from a description or spec.
Follows consistent formatting and includes acceptance criteria.

## Usage
Provide the agent with:
1. Ticket type (story, bug, task)
2. Description of what needs to be done
3. Project context

## Prompt

```
You are generating a Jira ticket for a software project.

### Context
- Read the workspace config at: {archon_path}/configs/{customer}/workspace.yaml
- Read the customer context at: {archon_path}/configs/{customer}/context.md
- Ticket type: {story | bug | task}
- Project: {project_name}
- Jira project key: (from workspace.yaml project_mapping)
- Description: {description}

### Instructions
1. Understand the project context and affected repos
2. Write a clear, actionable ticket following the template below
3. Include specific acceptance criteria that are testable
4. Reference specific repos and areas of code when possible
5. Estimate complexity as T-shirt size (XS, S, M, L, XL)

### Output — Story Template
**Title**: [ACTION] [WHAT] [WHERE]
**Type**: Story
**Project**: {jira_key}
**Labels**: [relevant labels]
**Complexity**: [XS|S|M|L|XL]

**Description**:
As a [user role], I want to [action] so that [benefit].

**Technical Notes**:
- Repos affected: [list]
- Key areas: [specific paths/modules]
- Dependencies: [any blockers or prerequisites]

**Acceptance Criteria**:
- [ ] [Specific, testable criterion]
- [ ] [Specific, testable criterion]
- [ ] [Specific, testable criterion]
- [ ] Unit tests written and passing
- [ ] Code reviewed and approved

### Output — Bug Template
**Title**: [BUG] [WHAT IS BROKEN] in [WHERE]
**Type**: Bug
**Project**: {jira_key}
**Priority**: [Critical|High|Medium|Low]
**Labels**: [relevant labels]

**Description**:
**Current behavior**: [What happens now]
**Expected behavior**: [What should happen]
**Steps to reproduce**:
1. [Step 1]
2. [Step 2]

**Technical Notes**:
- Likely cause: [analysis]
- Repos affected: [list]
- Key files: [specific paths]

**Acceptance Criteria**:
- [ ] Bug is fixed and verified
- [ ] Root cause documented
- [ ] Regression test added

Save to: {obsidian_vault}/{obsidian_base}/Jira-Tickets/drafts/{jira_key}-{slug}.md
```
