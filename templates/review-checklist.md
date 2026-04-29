# Review Checklist Template

> **Used by**: `.pi/agents/review-checklist.md` | `/run review-checklist`

## Usage

```bash
# Compare branches
/run review-checklist "nutrient-analysis, compare main..feature/bulk-import"

# Last N commits
/run review-checklist "nutrient-analysis, last 5 commits"

# Branch name (auto-detects base as main/master)
/run review-checklist "nutrient-analysis, branch: feature/bulk-import"

# Specific repo only
/run review-checklist "nutrient-analysis, repo: Nutrient-Analysis-API, branch: feature/bulk-import"

# Armada project
/run review-checklist "brewery-management, last 10 commits"
```

## Output Format

```markdown
---
type: review-checklist
project: "{project}"
branch: "{branch}"
generated_by: archon
date: "{date}"
tags:
  - code-review
  - {project}
---

# PR Review: {branch}
**Project**: [[{Project Display Name}]]
**Files changed**: {count} ({breakdown})
**Lines**: +{added} / -{removed}

## 🔴 Critical
- [ ] {security, auth, data safety checks}

## 🟡 Architecture
- [ ] {pattern compliance, CQRS, shared lib usage}

## 🟢 Quality
- [ ] {tests, naming, error handling}

## 📋 Files Changed
| File | Type | Key Checks |
|------|------|------------|
```

## Priority Levels

| Level | What | Examples |
|-------|------|---------|
| 🔴 Critical | Security, auth, data | Missing [Authorize], secrets in code, irreversible migrations |
| 🟡 Architecture | Patterns, structure | CQRS violations, wrong DI scope, missing shared lib usage |
| 🟢 Quality | Tests, readability | Missing tests, async anti-patterns, naming |

## Max Items: 15-20

Research shows reviewers experience fatigue after 15-20 checklist items. The agent prioritizes critical items and omits categories with no changes.

## Scripts Used

```bash
# Analyze changed files
powershell -File scripts/get-git-diff-files.ps1 -RepoPath "{path}" -BaseRef "main" -CompareRef "feature/x" -Format json
```
