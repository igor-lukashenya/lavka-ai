# Readiness Report Template

> **Used by**: `.pi/agents/readiness-report.md` | `/run readiness-report`
> **Chain**: `.pi/agents/pre-release.chain.md` | `/run-chain pre-release`

## Output Location

`{vault_path}/{obsidian_base}/Releases/{version}-readiness.md`

## Pre-Release Chain

```
workspace-resolver → review-checklist → dependency-check → release-notes → readiness-report
```

Run with:
```bash
/run-chain pre-release -- nutrient-analysis, from 1.172.4 to 1.172.5
```

Produces 2 files:
- `Releases/{version}.md` — release notes (from release-notes agent)
- `Releases/{version}-readiness.md` — readiness report (from readiness-report agent)

## Format

```markdown
---
type: readiness-report
project: "{project}"
version: "{version}"
status: "{go|conditional|no-go}"
generated_by: cr3w
date: "{date}"
tags:
  - readiness-report
  - {project}
---

# Release Readiness: [[{Project}]] v{version}
**Status**: ✅ GO / ⚠️ CONDITIONAL / ❌ NO-GO

## Validation Summary
### Code Review
- Result: ✅ / ⚠️ / ❌

### Dependencies
- Result: ✅ / ⚠️ / ❌

### Release Notes
- Generated: ✅

## ✅ Passed / ⚠️ Warnings / ❌ Blockers

## Deployment Checklist
- [ ] Migrations reviewed
- [ ] Config deployed to staging
- [ ] Rollback plan confirmed
- [ ] PO reviewed release notes
```

## Status Logic

| Condition | Status |
|-----------|--------|
| Any ❌ blockers | **NO-GO** |
| Any ⚠️ warnings, no blockers | **CONDITIONAL** |
| All ✅ passed | **GO** |
