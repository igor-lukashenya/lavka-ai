# Field Mapping by Tracker

Reference for `ticket-publisher`. Section names are the headings produced by
`ticket-writer`. "Description field" means the main body of the work item.
Field names vary by project configuration, so inspect the tracker's create
metadata (the MCP tool or CLI usually exposes it) before assuming a field
exists.

## Story and Task

| Ticket part | Jira | Azure DevOps | GitHub Issues | Linear |
|-------------|------|--------------|---------------|--------|
| Title (`##`) | Summary | Title | Title | Title |
| Type | Issue type (Story, Task) | Work item type (User Story, Task) | Label | Label |
| Complexity | Story points, or a size custom field | Story Points / Effort | Label (`size:M`) | Estimate |
| Labels | Labels | Tags | Labels | Labels |
| Description, Background, Requirements or Steps, Design, Technical Notes, Notes, Out of Scope | Description | Description | Body | Description |
| Acceptance Criteria | Acceptance Criteria custom field if the project has one, else last section of Description | Acceptance Criteria field | Last section of body | Last section of Description |

## Bug

| Ticket part | Jira | Azure DevOps | GitHub Issues | Linear |
|-------------|------|--------------|---------------|--------|
| Title (`##`) | Summary | Title | Title | Title |
| Priority | Priority | Priority (1-4) and Severity | Label | Priority |
| Environment | Environment field if present, else info panel at top of Description | System Info | `> [!NOTE]` alert at top of body | Blockquote at top of Description |
| Description (current vs expected), Background, Evidence, Impact, Technical Analysis, Notes, Out of Scope | Description | Description | Body | Description |
| Steps to Reproduce | Section of Description | Repro Steps field | Section of body | Section of Description |
| Acceptance Criteria | Acceptance Criteria custom field if present, else last section of Description | Acceptance Criteria field if the bug form has one, else last section of Description | Last section of body | Last section of Description |

Priority mapping from the ticket: Critical = highest, High = high,
Medium = medium, Low = low. For Azure DevOps use 1 = Critical through
4 = Low.

## Description Content Rules

- Keep the `###` headings and section order as drafted, except the
  `### Description` heading, which is dropped because the tracker field is
  already called Description.
- The body starts directly with the user story sentence (`As a / I want to /
  So that`) for stories, Current/Expected behavior for bugs, or the task
  summary for tasks.
- If Environment has no field and is shown as a panel, the panel comes first,
  before the story or behavior text.
- Technical Notes stay in the Description, below the business sections, so
  non-technical readers can stop before them.
- Acceptance Criteria stay as a plain bullet list, one criterion per bullet,
  so each is independently verifiable. In trackers with a dedicated field, do
  not repeat them in the Description.
- No checkboxes, no em or en dashes, no invented keys or links.

## Markup Notes

- Jira: MCP tools and `acli` may accept markdown; older `jira` CLI versions
  need Jira wiki markup. Use whatever the tool documents.
- Azure DevOps: fields accept HTML. Convert markdown headings and lists to
  HTML when setting Description or Acceptance Criteria.
- GitHub and Linear: markdown as is.
