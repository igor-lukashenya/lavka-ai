---
name: pre-release
description: Full pre-release validation workflow - code review checklist, dependency audit, release notes generation, and Go/No-Go readiness report. Provide project name and version range (e.g., "nutrient-analysis, from 1.172.4 to 1.172.5").
---

## cr3w-workspace-resolver

Resolve the workspace configuration for the project mentioned in: {task}

Do not edit or create any files - return the resolved config as text output only.

## cr3w-review-checklist

progress: true

Generate a code review checklist for the release. Analyze the changes between the versions specified.

Original task: {task}

Workspace context:
{previous}

## cr3w-dependency-check

progress: true

Audit dependencies for all repos in this project. Check for vulnerabilities, outdated packages, and version mismatches.

Original task: {task}

Previous findings:
{previous}

## cr3w-release-notes

progress: true

Generate release notes for this version. Use the tag range or date range from the original task.

Original task: {task}

Previous findings:
{previous}

## cr3w-readiness-report

progress: true

Aggregate all previous validation results into a Go/No-Go readiness report. Include the code review findings, dependency audit results, and release notes status.

Original task: {task}

All validation results:
{previous}
