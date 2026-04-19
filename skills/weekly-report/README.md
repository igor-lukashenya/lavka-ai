# Skill: Weekly Report

## Purpose
Compile a weekly summary of work across all customer projects.
Scans git logs, aggregates changes, and produces an Obsidian-friendly report.

## Usage
Run at the end of each week (or whenever you need a summary).

## Prompt

```
You are generating a weekly engineering report.

### Context
- Read the workspace config at: {archon_path}/configs/{customer}/workspace.yaml
- Customer: {customer_name}
- Week: {YYYY-Www} (e.g., 2026-W17)
- Date range: {start_date} to {end_date}
- Author filter: {git_author_name_or_email} (optional, to filter only your commits)

### Instructions
1. For each project in workspace.yaml:
   a. Navigate to each repo
   b. Run: git log --after="{start_date}" --before="{end_date}" --author="{author}" --oneline
   c. Group commits by repo and summarize what changed
2. Compile into a structured weekly report
3. Highlight: new features, bug fixes, refactoring, infrastructure changes
4. Note any PRs opened/merged/reviewed

### Output Format
# Weekly Report: {customer} — {YYYY-Www}
**Period**: {start_date} → {end_date}

## Summary
<!-- 3-5 sentence high-level summary of the week -->

## By Project

### {Project Name}
**Repos touched**: [list]

#### Highlights
- [Key accomplishment 1]
- [Key accomplishment 2]

#### Commits
| Repo | Count | Summary |
|------|-------|---------|
| Repo-Name | N | Brief summary |

#### PRs
| Repo | PR | Status | Title |
|------|-----|--------|-------|
| Repo-Name | #123 | Merged | Title |

## Next Week
<!-- Placeholder for manual input -->
-

## Blockers / Risks
<!-- Anything that slowed you down or may affect next week -->
-

Save to: {obsidian_vault}/{obsidian_base}/Weekly-Reports/{YYYY-Www}.md
```

## Automation
This skill can be triggered via a script. See `scripts/generate-weekly-report.ps1`.
