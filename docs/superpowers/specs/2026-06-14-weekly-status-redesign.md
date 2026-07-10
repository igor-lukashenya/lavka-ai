# Weekly Status Agent Redesign

**Date:** 2026-06-14
**Status:** Approved

## Problem Statement

The `cr3w-weekly-status` agent has several issues that limit its usefulness:

1. **Not portable** - Uses Pi-specific frontmatter fields (`systemPromptMode`, `inheritProjectContext`, `inheritSkills`, `output`, `defaultProgress`) that cause silent failures in Copilot CLI and Claude Code.
2. **Git-only data source** - Relies entirely on git commit scanning. Merged stories that have not been tested or released may incorrectly appear in manager reports.
3. **No Obsidian frontmatter** - The output file has no YAML frontmatter properties, making it hard to filter/query in Obsidian. The `cr3w-weekly-synthesis` agent does have frontmatter; the status agent should too.
4. **No story input prompt** - If no story data is provided, the agent silently falls back to git only. It should stop and ask.
5. **Weak business value framing** - Descriptions are "what was done" focused. Managers need to understand WHY something matters and what opportunities it creates.
6. **Tech jargon not filtered** - Descriptions can include framework names, library names, and implementation details that are meaningless to non-technical managers.
7. **Format inconsistency** - The "Parent Summary / Summary" column-based grouping from Jira/Azure DevOps exports is not addressed.

## Design

### Input Handling

The agent must detect what story data was provided before generating a report. Story data can be:

- A path to a Jira or Azure DevOps CSV/Excel export
- A pasted list of stories (free text, one per line, with optional parent/epic prefix)
- No input provided

**If no story data is detected in the task message, the agent must stop and ask the user to provide it.** It should not silently generate a report from git alone.

Git scanning always runs as a supplementary source and is merged with user-provided data. Stories present in both sources are deduplicated. Git data fills gaps for items not in the user's list (e.g., bug fixes, small tasks).

Git scanning uses the existing `parse-git-tickets.ps1` script.

### Config Resolution (Portable)

The agent first attempts `cr3w_resolve` (available in Pi). If `cr3w_resolve` is not available as a tool, it falls back to reading `.pi/cr3w/workspace.yaml` directly from the current working directory. This makes the agent functional in Copilot CLI and Claude Code without any setup changes.

### Report Generation

Stories are grouped by **Epic / Parent** (from the "Parent Summary" column in exports, or from the parent prefix in free-text lists). Each group becomes one bullet point synthesizing all stories under that epic.

Bug-related stories that cannot be grouped under any feature epic go into a single **Bug Fixes** bullet.

#### Business Value Framing

Every bullet MUST explain:

1. **What** was done (in plain English)
2. **Why** it matters (business impact, efficiency gain, risk reduction)
3. **What it enables** for the team or customers (new capability, improved experience)

If only one story is in a group, keep the bullet concise (1-2 sentences). If multiple stories are in a group, synthesize them into a coherent 2-4 sentence paragraph.

#### Language Rules

- No framework or library names (e.g., Swagger, .NET, Angular, React, Azure, SQL) unless the name is a product the manager already knows (e.g., Jira, Office 365)
- No ticket IDs (e.g., COR-12345)
- No raw commit messages
- No links or URL references
- No code snippets or technical terms
- Write in past tense, professional tone
- Write for a non-technical audience

### Output Format

The generated file must use this exact structure:

```markdown
---
date: {YYYY-Www}
type: weekly-status
project: {project_display_name}
generated_by: cr3w
week_ending: {YYYY-MM-DD of Friday}
tags:
  - weekly-status
---

- **{Epic Name}:** {Polished description - what was done, why it matters, what it enables}.
- **{Another Epic}:** {Description}.
- **Bug Fixes:** {Aggregated description of all bugs fixed, what was wrong, and what was resolved}.
```

### Frontmatter Properties

| Property | Value |
|---|---|
| `date` | ISO week format: `YYYY-Www` |
| `type` | `weekly-status` (fixed) |
| `project` | Project display name from workspace config |
| `generated_by` | `cr3w` (fixed) |
| `week_ending` | Date of the Friday of the report week |
| `tags` | `[weekly-status]` |

### File Naming and Location

`{vault_path}/{obsidian_base}/{weekly_status_subfolder}/{PREFIX} Weekly Report {YYYY-MM-DD}.md`

Where `{YYYY-MM-DD}` is the Friday date of the week.

### Portability

The agent frontmatter must be stripped of all Pi-specific fields. The following fields are **removed**:

- `systemPromptMode: replace`
- `inheritProjectContext: true`
- `inheritSkills: true`
- `output: false`
- `defaultProgress: true`

The agent becomes a plain markdown file readable by any AI tool. Pi will still honor the remaining standard fields (`name`, `description`, `model`, `thinking`, `tools`). Other tools will treat the frontmatter as metadata and the body as the system prompt.

### Tools Required

`read, write, bash, grep, glob` - all universally available across Pi, Copilot CLI, and Claude Code.

`cr3w_resolve` - used if available (Pi), gracefully skipped otherwise.

## Validation Against User Requirements

The user provided these requirements for report format:

> Prepare reports, and group tasks into categories using "Parent Summary" column, and "Summary" to build description what was done.

Satisfied by: grouping by parent/epic from parsed input data.

> Use "Summary" as content, but rephrase that into a more readable and coherent text. There should be a paragraph of one or more sentences for each group.

Satisfied by: synthesis rule - one bullet per group, content derived from story summaries.

> You don't just need to restate the tasks. Don't generate large paragraphs if there was only one task done.

Satisfied by: length rule - 1-2 sentences for single-story groups, 2-4 sentences for multi-story groups.

> Report should be presented as a bullet list with format: `- {Parent summary}: {Summary}`

Satisfied by: output format `- **{Epic Name}:** {description}`.

> Don't include any references or links.

Satisfied by: language rule - no links, no ticket IDs.

> This report is for non-technical managers. Keep it simple, avoid technical words.

Satisfied by: language rules - no jargon, no framework names, business value framing required.

## Files Changed

- `agents/cr3w-weekly-status.md` - Rewritten per this spec
