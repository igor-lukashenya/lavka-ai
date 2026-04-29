# Weekly Synthesis Template

> **Used by**: `.pi/agents/weekly-synthesis.md` | `/run weekly-synthesis`

## Output Location

`{vault_path}/3 Projects/{project}/Weekly Notes/{YYYY-Www}.md`

Personal cross-project summary. One file per week.

## Format

```markdown
---
date: "{YYYY-Www}"
type: weekly-synthesis
generated_by: archon
tags:
  - weekly-synthesis
---

# Weekly Synthesis — {YYYY-Www}
**Period**: {monday} to {friday}

## Summary
[3-5 sentences about the week in first person]

## By Project

### [[{Project Display Name}]]
- **Highlights**: [Key accomplishments]
- **Commits**: {count} across {repo_count} repos
- **Tickets**: [[TICKET-1]] (done), [[TICKET-2]] (in progress)
- **Decisions**: [from daily log Manual Notes]
- **Blockers**: [from daily log Manual Notes]

## Decisions Made This Week
- [aggregated from daily logs]

## Open Blockers
- [unresolved items]

## Next Week Focus
<!-- Fill in manually -->
- 
```

## Data Sources

1. Daily log files: `{vault_path}/{obsidian_base}/Daily Notes/{date}.md`
2. Git activity: `scripts/parse-git-tickets.ps1`
3. Manual notes from daily logs' "Manual Notes" sections

## Notes

- Written in first person ("I focused on...", "Main effort was...")
- Uses Obsidian wikilinks: `[[Project Name]]`, `[[TICKET-ID]]`
- Only include Decisions/Blockers sections if daily logs contain them
- Leave "Next Week Focus" for manual input
