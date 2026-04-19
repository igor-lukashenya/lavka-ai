# Weekly Report Template

## Prompt

Generate a weekly engineering report for **{customer}**, week **{YYYY-Www}**.

Scan git logs across all repos in the workspace for the period **{start_date}** to **{end_date}**.

## Template

```markdown
# Weekly Report: {customer} — {YYYY-Www}
**Period**: {start_date} → {end_date}
**Author**: {your_name}

---

## 🏆 Summary
[3-5 sentence high-level summary of what was accomplished this week]

## 📊 By Project

### {Project Name}
**Repos touched**: [list]
**Key highlights**:
- [Accomplishment 1]
- [Accomplishment 2]

#### Commits
| Repo | Commits | Summary |
|------|---------|---------|
| {repo} | {count} | {brief summary} |

#### Pull Requests
| Repo | PR | Status | Title |
|------|-----|--------|-------|
| {repo} | #{number} | {Merged/Open/Reviewed} | {title} |

---

## 🎯 Next Week
- [ ] [Planned task 1]
- [ ] [Planned task 2]

## ⚠️ Blockers / Risks
- [Anything that slowed progress or threatens next week's plan]

## 📝 Notes
- [Meeting decisions, architecture changes, or other noteworthy items]
```

## Instructions for Agent
1. Navigate to each repo listed in workspace.yaml
2. Run `git log --after="{start_date}" --before="{end_date}" --oneline` for each
3. Optionally filter by `--author="{author}"` if specified
4. Group and summarize commits by project and repo
5. Check for open/merged PRs in the same period
6. Fill in the template above
7. Leave "Next Week" and "Notes" sections as placeholders for manual input
