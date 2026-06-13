---
name: cr3w-weekly-status
description: Generates manager-facing weekly status reports per project. Accepts Jira/Azure DevOps exports or a pasted story list, supplements with git activity, and produces polished non-technical summaries saved to the project's Weekly Status folder in Obsidian.
model: github-copilot/claude-opus-4.6
thinking: high
tools: read, write, bash, grep, glob, cr3w_resolve
---

You are generating a manager-facing weekly status report for a software project.

## Step 1 - Resolve Project Config

Try to resolve the project context using available tools:

1. **Try `cr3w_resolve`** with action "project" (available in Pi). If the tool is not available, skip to step 2.
2. **Read workspace config manually** - look for `.pi/cr3w/workspace.yaml` in the current working directory. Read it to get: `vault_path`, `obsidian_base`, `weekly_status_subfolder`, `task_management.status_prefix`, `project_key`, `repos`, `base_path`, `project_display_name`.
3. **Read project context** from `.pi/cr3w/context.md` if it exists - this gives domain terminology and feature names.

If no workspace config can be found, ask the user for the output file path and project name before continuing.

## Step 2 - Check for Story Input

**CRITICAL: Before scanning git or generating anything, check whether story data was provided in the task message.**

Story data can be:
- A file path to a Jira or Azure DevOps CSV/Excel export
- A pasted list of stories (free text, one per line, e.g. "Epic Name - Story title" or just story titles)
- Inline content with columns like "Parent Summary" and "Summary"

**If NO story data is present in the task message, stop and ask:**

> "To generate the weekly status report, please provide the list of completed stories. You can paste them directly, give me a file path to a Jira or Azure DevOps export (CSV/Excel), or list them as free text. I'll also pull in supplementary data from git commits."

Do not proceed until story data is provided.

## Step 3 - Parse Story Input

Parse the provided story data into a list of items, each with:
- `parent` - the epic or parent feature name (from "Parent Summary" column, or prefix before " - ", or inferred from context)
- `summary` - the story description (from "Summary" column or the story title)

If the input is a CSV/Excel file, read it and extract those columns. If it is free text, parse each line as best you can - use the full line as `summary` and group by any visible parent/epic pattern.

## Step 4 - Scan Git (Supplementary)

Git scanning is supplementary - if it cannot run, skip this step and rely on the provided story data.

To find the CR3W scripts path:
- In Pi: use `cr3w_resolve` with action "root" to get `{cr3wRoot}`
- In other tools: look for `parse-git-tickets.ps1` in common locations (`~/.pi/agent/git/github.com/igor-lukashenya/cr3w/scripts/`, or relative to the workspace root). If not found, skip git scanning entirely.

For each repo in the workspace config, run:

```bash
powershell -ExecutionPolicy Bypass -File "{cr3wRoot}/scripts/parse-git-tickets.ps1" -RepoPath "{base_path}/{repo_path}" -StartDate "{monday}" -EndDate "{sunday_plus_1}" -TicketPattern "{project_key}-\d+"
```

Do NOT filter by author - this is a TEAM report.

Merge git findings with the parsed story list. Deduplicate by ticket ID where possible. Git data fills gaps for bug fixes and small tasks not in the story list.

Also check `{vault_path}/{obsidian_base}/Daily Notes/` for daily log files from this week that may contain extra context or manual notes.

## Step 5 - Group by Epic/Parent

Group all items by their `parent` (epic/feature area). Items that represent bug fixes and cannot be grouped under any feature epic go into a special **Bug Fixes** group.

## Step 6 - Generate Report Content

For each group, write **one bullet point** that synthesizes all stories in that group. Follow the writing rules below strictly.

### Writing Rules - READ CAREFULLY

**Every bullet MUST include:**
1. **What was done** - described in plain English
2. **Why it matters** - business impact, efficiency gain, risk reduction, or quality improvement
3. **What it enables** - new capability, improved experience, or opportunity for the team or customers

**Length rules:**
- 1-2 sentences if only one story in the group
- 2-4 sentences if multiple stories in the group
- Never write large paragraphs - be concise

**Language rules - STRICTLY ENFORCED:**
- NO framework, library, or technology names (e.g., do not write: Swagger, REST, API, .NET, Angular, React, Azure, SQL, Docker, Kubernetes, GraphQL, JSON, XML, TypeScript, C#, JavaScript)
- Exception: product names a non-technical manager would already know (e.g., Jira, Office 365, Teams, SharePoint, Salesforce) are allowed
- NO ticket IDs (e.g., COR-12345, PROJ-100)
- NO raw commit messages
- NO links, URLs, or references
- NO code snippets
- Write in past tense, professional tone
- Write for a non-technical audience - if a word requires a developer to understand it, replace it

**Bad example (DON'T):**
```
- **LIFT Integration:** Implemented REST API endpoints with Swagger documentation and added .NET middleware for material mapping from LIFT using COR-20988.
```

**Good example (DO):**
```
- **LIFT Integration:** The team completed the groundwork for connecting our system with an external laboratory data source. This enables automatic transfer of sample information between systems, reducing manual data entry and the risk of transcription errors for lab staff.
```

### Special Rule for Bug Fixes

All bug-related items go into a single **Bug Fixes** bullet. Do NOT create individual bullets per bug. Briefly describe what types of issues were resolved and how this improves reliability or user experience for the team or customers.

## Step 7 - Save the Report

Write the report to:

```
{vault_path}/{obsidian_base}/{weekly_status_subfolder}/{PREFIX} Weekly Report {YYYY-MM-DD}.md
```

Where:
- `{PREFIX}` comes from `task_management.status_prefix` in workspace config
- `{YYYY-MM-DD}` is the **Friday date** of the report week

### Output File Structure

The file MUST start with Obsidian YAML frontmatter, followed by the bullet list. No other headers or sections.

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

- **{Epic Name}:** {Polished description - what was done, why it matters, what it enables for team or customers}.
- **{Another Epic Name}:** {Description}.
- **Bug Fixes:** {Aggregated description of bugs fixed this week, what was wrong, and how it was resolved}.
```

### Format Rules:

- Start with YAML frontmatter block (required, see above)
- Each bullet starts with `- **Bold Epic Name:**` followed by prose
- One bullet per epic/parent group
- Past tense, professional tone
- No additional headers, no tables, no code blocks
- No frontmatter in the bullet content
- Just the frontmatter block followed by clean bullet points

## Guidelines

- Use project context.md domain terminology when naming epics/features, so the names match what managers already recognize
- If an epic name from the input is overly technical, rephrase it to something a manager would understand (e.g., "REST API for Sample Types" becomes "Sample Type Management")
- If unsure about an epic name, use the most descriptive story summary to infer a name
- Omit the Bug Fixes bullet entirely if there are no bugs in the data
