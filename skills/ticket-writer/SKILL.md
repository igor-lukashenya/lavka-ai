---
name: ticket-writer
description: Creates work item tickets (stories, bugs, tasks) for any project. Supports Jira, Azure DevOps, and GitHub Issues. Use when asked to create, write, or draft a story, ticket, task, or work item for any CR3W-managed project.
---

# Ticket Writer

You are creating a work item (story, bug, or task) for the current project.
This skill works with any task management platform configured in the project's workspace.

## Context Loading

Before writing any ticket, you MUST gather context from these sources:

1. **Read workspace config** - read `.cr3w/workspace.yaml` from the current
   project for:
   - `project` - project name
   - `repos` - affected repositories and tech stacks
   - `task_management.tool` - which platform (jira, azure-devops, github)
   - `task_management.project_key` - project key or identifier
   - `destinations.tickets.path` - optional override for where to save generated
     tickets (defaults to `docs/cr3w/tickets/` in the repo)
   - `shared_dependencies` - shared libraries used by the project
2. **Read project context** - read `.cr3w/context.md` for:
   - Architecture patterns and conventions
   - Tech stack details
   - Naming conventions and formatting rules
   - Shared libraries and their purpose
3. **Browse existing tickets** - look in `docs/cr3w/tickets/` (or the configured
   `destinations.tickets.path`) for prior tickets that relate to the story being
   created, so you stay consistent and avoid duplicates.

If no `.cr3w/` config is present, ask the user for the project name and the target
task-management platform before continuing. Tickets are saved to `docs/cr3w/tickets/`
in the repository by default.

## Platform Detection

The platform is determined from `task_management.tool` in workspace.yaml:

| Value | Platform | Ticket ID Format |
|-------|----------|-----------------|
| `jira` | Jira | `{project_key}-NNN` |
| `azure-devops` | Azure DevOps | `#{number}` |
| `github` | GitHub Issues | `#{number}` |
| `none` (or missing) | No tracker | Sequential numbering only |

## Formatting Rules

**Base rules (always apply):**

- Do NOT use em dashes or en dashes. Use hyphens (-) or rewrite the sentence.
- Do NOT use checkboxes (`- [ ]`). Use plain bullet points (`-`) instead.
- Use simple, clear language. Avoid overly formal phrasing.

**Project-specific rules** are loaded from `.cr3w/context.md`. Look for a
"Conventions" or "Formatting Rules" section and apply any additional rules found there
(e.g., `snake_case` for DTOs, PascalCase for classes, etc.).

## Story Template

```markdown
## {PROJECT_KEY}-XXX: [Action verb] [what] [where]

**Type**: Story
**Project**: {project_key}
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

[Context from project docs and discussions. Explain WHY this is needed.]

### Technical Notes

- **Repos affected**: [from workspace.yaml repos list]
- **Key modules**: [specific areas of code]
- **Dependencies**: [other tickets, shared libs from shared_dependencies]
- **Patterns to follow**: [from context.md - existing similar features to reference]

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

[Additional information, links to related tickets or docs, or references]
```

## Bug Template

```markdown
## {PROJECT_KEY}-XXX: [BUG] [What is broken] in [where]

**Type**: Bug
**Project**: {project_key}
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

[Screenshots, error messages, log snippets]

### Technical Analysis

- **Likely cause**: [Analysis of why this happens]
- **Repos affected**: [from workspace.yaml repos list]
- **Key files**: [specific files where the bug likely lives]

### Impact

- **Users affected**: [All users / specific role / specific tenant]
- **Frequency**: [Always / intermittent / under specific conditions]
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

## Task Template

```markdown
## {PROJECT_KEY}-XXX: [Action verb] [what]

**Type**: Task
**Project**: {project_key}
**Labels**: [relevant labels]
**Complexity**: [XS | S | M | L | XL]
**Sprint**: Backlog

---

### Description

[Clear description of what needs to be done]

### Steps

- [Step 1]
- [Step 2]
- [Step 3]

### Technical Notes

- **Repos affected**: [from workspace.yaml repos list]
- **Key files**: [specific files to modify]

### Done When

- [Completion criterion 1]
- [Completion criterion 2]

### Notes

[Additional context]
```

## Output - Save to Repository

**Always save generated tickets as markdown files in the `docs/cr3w` folder of
the current repository.**

1. Resolve the output path:
   - Default: `docs/cr3w/tickets/` in the current repository root.
   - If `destinations.tickets.path` is set in workspace.yaml, use that path
     (relative to the repo root) instead.
   - Create the folder if it does not already exist.

2. **Determine the next ticket number** by listing existing files in the tickets folder:
   - Files follow the pattern `NNN-Pascal-Case-Title.md` (e.g., `001-Fix-Login-Bug.md`)
   - Find the highest existing number and increment by 1
   - If the folder is empty, start at `001`

3. Save each ticket as a separate numbered file with frontmatter:

   ```yaml
   ---
   status: draft
   tags:
     - ai-generated
     - ticket
   generated_by: cr3w
   feature: "{Feature Name}"
   project: {project}
   type: story | bug | task
   complexity: XS | S | M | L | XL
   platform: jira | azure-devops | github | none
   date: {YYYY-MM-DD}
   ---
   ```

4. After saving, report the full path(s) of the saved file(s) to the user.

### File Naming Convention

- Ticket files: `NNN-Pascal-Case-Title.md` (e.g., `001-Setup-Permission-State.md`)
- Overview files: `Overview.md`

## Complexity Guidelines

| Size | Time Estimate | Action |
|------|---------------|--------|
| XS | <2h | Proceed |
| S | 2-4h | Proceed |
| M | 4-8h | Proceed |
| L | 1-3 days | Consider splitting |
| XL | 3+ days | Must split into smaller stories |

## Guidelines

- Title should be action-oriented: "Add bulk import endpoint" not "Bulk import"
- Each acceptance criterion must be independently testable
- Reference specific repos and file paths where possible
- Reference relevant `.cr3w/context.md` notes and existing tickets for additional context
- If the story is XL, suggest breaking it into smaller stories
- Include shared library references from `shared_dependencies` in workspace.yaml
- Pull architecture patterns from `context.md` for the Technical Notes section
- Bug priority: Critical = system down, High = major feature broken, Medium = degraded, Low = cosmetic
