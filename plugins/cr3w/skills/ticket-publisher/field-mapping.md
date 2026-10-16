# Field Mapping by Tracker

Reference for `ticket-publisher`. Section names are the headings produced by
`ticket-writer` (light) and `ticket-writer-detailed`. "Description field" means the main body of the work item.
Field names vary by project configuration, so inspect the tracker's create
metadata (the MCP tool or CLI usually exposes it) before assuming a field
exists.

## Light Tickets (ticket-writer)

| Ticket part | Jira | Azure DevOps | GitHub Issues | Linear |
|-------------|------|--------------|---------------|--------|
| Title (`##`) | Summary | Title | Title | Title |
| Type | Issue type (Story, Bug, Task) | Work item type (User Story, Bug, Task) | Label | Label |
| Complexity | Story Points custom field, else Original Estimate | Story Points, Effort or Size | `size:` label if the project uses them, else omit | Estimate (team scale) |
| Labels | Labels | Tags | Labels | Labels |
| Opening paragraph, bullets, any user-requested extra section | Description | Description (Repro Steps for bugs when the form has it) | Body | Description |
| Acceptance Criteria | Acceptance Criteria custom field (always; if missing, ask the user, never merge silently) | Acceptance Criteria field | Own `### Acceptance Criteria` section at end of body (no field exists) | Own section at end of Description (no field exists) |

Light tickets carry no Priority or Environment. Leave those tracker fields
empty unless the user supplies a value. Complexity uses the Estimate Scale
below.

## Story and Task (detailed)

| Ticket part | Jira | Azure DevOps | GitHub Issues | Linear |
|-------------|------|--------------|---------------|--------|
| Title (`##`) | Summary | Title | Title | Title |
| Type | Issue type (Story, Task) | Work item type (User Story, Task) | Label | Label |
| Complexity | Story Points custom field, else Original Estimate | Story Points, Effort or Size | `size:` label if the project uses them, else omit | Estimate (team scale) |
| Parent | `parent` (Epic), or Epic Link on older projects | Parent link to Feature or Epic | Sub-issue of a parent issue, or milestone | Parent issue or Project |
| Labels | Labels | Tags | Labels | Labels |
| Description, Background, Requirements or Steps, Design, Technical Notes, Notes, Out of Scope | Description | Description | Body | Description |
| Acceptance Criteria | Acceptance Criteria custom field (always; if missing, ask the user, never merge silently) | Acceptance Criteria field | Own `### Acceptance Criteria` section at end of body (no field exists) | Own section at end of Description (no field exists) |

## Estimate Scale

Default mapping, used when neither `destinations.tickets.estimate` nor the
project's existing tickets define a scale:

| Complexity | Story points |
|------------|--------------|
| XS | 1 |
| S | 2 |
| M | 3 |
| L | 5 |
| XL | 8 (should be split first) |

Bugs usually carry no estimate. Set one only if the project estimates bugs.

## Bug (detailed)

| Ticket part | Jira | Azure DevOps | GitHub Issues | Linear |
|-------------|------|--------------|---------------|--------|
| Title (`##`) | Summary | Title | Title | Title |
| Priority | Priority | Priority (1-4) and Severity | Label | Priority |
| Environment | Environment field if present, else info panel at top of Description | System Info | `> [!NOTE]` alert at top of body | Blockquote at top of Description |
| Description (current vs expected), Background, Evidence, Impact, Technical Analysis, Notes, Out of Scope | Description | Description | Body | Description |
| Steps to Reproduce | Section of Description | Repro Steps field | Section of body | Section of Description |
| Acceptance Criteria | Acceptance Criteria custom field (always; if missing, ask the user, never merge silently) | Acceptance Criteria field (always; if missing, ask the user) | Own `### Acceptance Criteria` section at end of body (no field exists) | Own section at end of Description (no field exists) |

Priority mapping from the ticket: Critical = highest, High = high,
Medium = medium, Low = low. For Azure DevOps use 1 = Critical through
4 = Low.

## Description Content Rules

- Keep the `###` headings and section order as drafted, except the
  `### Description` heading, which is dropped because the tracker field is
  already called Description.
- The body of light tickets starts directly with the opening paragraph (no heading). For detailed
  tickets it starts with the user story sentence (`As a / I want to /
  So that`) for stories, Current/Expected behavior for bugs, or the task
  summary for tasks.
- If Environment has no field and is shown as a panel, the panel comes first,
  before the story or behavior text.
- Technical Notes stay in the Description, below the business sections, so
  non-technical readers can stop before them.
- Acceptance Criteria stay as a plain bullet list, one criterion per bullet,
  so each is independently verifiable. They always go in their own field and
  are never repeated in the Description.
- No checkboxes, no em or en dashes, no invented keys or links.

## Markup Notes

- Jira: MCP tools and `acli` may accept markdown; older `jira` CLI versions
  need Jira wiki markup. Use whatever the tool documents.
- Azure DevOps: fields accept HTML. Convert markdown headings and lists to
  HTML when setting Description or Acceptance Criteria.
- GitHub and Linear: markdown as is.
