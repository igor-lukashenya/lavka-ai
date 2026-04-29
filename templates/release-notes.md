# Release Notes Template

> **Used by**: `.pi/agents/release-notes.md` | `/run release-notes`

## Output Location

`{vault_path}/{obsidian_base}/Releases/{version-or-date}.md`

- Tag-based: `Releases/1.172.5.md`
- Date-based: `Releases/2026-04-28.md`

## Format

```markdown
---
type: release-notes
project: "{project}"
version: "{version}"
release_date: "{date}"
previous_version: "{previous_version}"
generated_by: archon
status: draft
tags:
  - release-notes
  - {project}
repos:
  - "{Repo-API} {version}"
  - "{Repo-UI} {version}"
---

# [[{Project Display Name}]] — Release {version}
**Date**: {release_date}
**Previous**: [[{previous_version}]]

## Highlights
- [Most impactful change]
- [Second most impactful]

## Features
- **Feature Name:** Polished prose about what was delivered and its business impact.
- **Another Feature:** Focus on what users can now do.

## Bug Fixes
- **Issue Summary:** What was wrong and how it was fixed.

## Improvements
- **Area Improved:** What changed and why it matters.

## Technical Notes
- New API endpoints: [if any]
- Database migrations: [if any]
- Dependency updates: [if any]
- Breaking changes: [if any, with migration steps]

## Commits
| Repo | Commits | Tickets |
|------|---------|---------|
| Repo-API | N | TICKET-1, TICKET-2 |
| Repo-UI | N | TICKET-3 |
```

## Scoping Methods

| Method | Input | Git command |
|--------|-------|-------------|
| Tag-to-tag | `from v1.170.0 to v1.171.0` | `git log v1.170.0..v1.171.0` |
| Date range | `from 2026-04-14 to 2026-04-28` | `git log --after --before` |
| Latest | `latest release` | Auto-detect from `get-git-tags.ps1` |

## Scripts Used

```bash
# Detect tags
powershell -File scripts/get-git-tags.ps1 -RepoPath "{path}" -Format json

# Parse commits (tag-based)
powershell -File scripts/parse-git-tickets.ps1 -RepoPath "{path}" -FromTag "{from}" -ToTag "{to}" -TicketPattern "{key}-\d+"

# Parse commits (date-based)
powershell -File scripts/parse-git-tickets.ps1 -RepoPath "{path}" -StartDate "{start}" -EndDate "{end}" -TicketPattern "{key}-\d+"
```

## Style Rules

- Same as weekly-status: `- **Bold Name:**` followed by polished prose
- Group related tickets under meaningful feature headings
- Write for mixed audience (managers + devs)
- Omit empty sections
- Use `[[wikilinks]]` for project names and version references
