---
name: end-of-week
description: Friday end-of-week workflow - generates manager-facing weekly status reports for each project, then compiles a personal weekly synthesis from daily logs. Provide project name(s) or "all projects" and optionally the week.
---

## cr3w-workspace-resolver

Resolve workspace configuration for the project(s) mentioned in: {task}
nDo not edit or create any files - return the resolved config as text output only.
If "all projects" is specified, list all configured projects.

## cr3w-weekly-status

progress: true

Generate manager-facing weekly status reports for each project.
Create a separate status report for each project with team git activity.

Original task: {task}

Workspace context:
{previous}

## cr3w-weekly-synthesis

progress: true

Compile a personal weekly synthesis from the daily logs and git activity.
Read daily log files from each project's Daily Notes folder for this week.

Original task: {task}

Weekly status context:
{previous}
