# Daily Log Template

> **Used by**: `.pi/agents/daily-log.md` | `/run daily-log`

## Output Location

`{vault_path}/{obsidian_base}/Daily Notes/{YYYY-MM-DD}.md`

One file per project per day. Only generated for projects with git activity.

## Format

```markdown
---
date: "{YYYY-MM-DD}"
type: daily-log
project: "{project-name}"
scope: "{me|team}"
generated_by: archon
tags:
  - daily-log
  - {project-name}
---

# [[{Project Display Name}]] — {YYYY-MM-DD}

## Git Activity
- {commit summary grouped by topic} ({TICKET-ID})
- {another group of commits}

## Tickets Referenced
- [[{TICKET-ID}]]: {brief description}

## PRs
- Merged: {merge descriptions}

## Manual Notes
<!-- Decisions, blockers, context — add your notes here -->
- 
```

## Git Commands

```bash
# Parse git activity with ticket extraction
powershell -File scripts/parse-git-tickets.ps1 -RepoPath "{path}" -StartDate "{date}" -EndDate "{date+1}" -TicketPattern "{key}-\d+" -AuthorFilter "{author}"
```

## Notes

- `[[{Project Display Name}]]` uses the vault folder name from `destinations.obsidian.base`
- `[[{TICKET-ID}]]` creates Obsidian wikilinks for ticket references
- Manual Notes section is never overwritten by the agent
