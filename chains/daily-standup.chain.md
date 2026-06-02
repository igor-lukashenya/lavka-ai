---
name: daily-standup
description: Morning standup prep - resolves project configs and generates daily engineering logs for all active projects. Shows git activity, ticket references, and leaves space for manual notes.
---

## cr3w-workspace-resolver

Resolve workspace configuration for the project(s) mentioned in: {task}
nDo not edit or create any files - return the resolved config as text output only.
If "all projects" is specified, list all configured projects.

## cr3w-daily-log

progress: true

Generate daily engineering logs based on the workspace context below.
Create a separate daily log for each project that has git activity.

Original task: {task}

Workspace context:
{previous}
