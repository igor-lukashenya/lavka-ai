# Weekly Report Template

> **Used by**: `.pi/agents/reporter.md` | `/run reporter`

## Template

```markdown
---
type: weekly-report
customer: "{customer}"
week: "{YYYY-Www}"
period: "{start_date} - {end_date}"
generated_by: archon-reporter
generated_at: "{datetime}"
status: draft
tags:
  - ai-generated
  - weekly-report
  - "{customer}"
---

# Weekly Report: {customer} - {YYYY-Www}
**Period**: {start_date} to {end_date}

## Summary
[3-5 sentence high-level summary of what was accomplished this week]

## By Project

### {Project Name}
**Repos touched**: [list]

#### Highlights
- [Key accomplishment 1]
- [Key accomplishment 2]

#### Commits
| Repo | Count | Summary |
|------|-------|---------|
| Repo-Name | N | Brief summary of changes |

#### Pull Requests
| Repo | PR/Merge | Title |
|------|----------|-------|
| Repo-Name | abc1234 | Description |

## Next Week
- [Placeholder for manual input]

## Blockers / Risks
- [Anything that slowed progress or may affect next week]
```

## Git Commands

```bash
# Commits for the week (per repo)
git log --after="{start}" --before="{end}" --author="{author}" --oneline --no-merges

# Merge commits (PRs)
git log --after="{start}" --before="{end}" --oneline --merges
```

## Save To

`{vault_path}/{obsidian_base}/Weekly-Reports/{YYYY-Www}.md`
