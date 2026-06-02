---
name: project-onboard
description: Full project onboarding workflow - scans a project directory, generates CR3W configuration, registers the project, and syncs overlay files. Provide a project path and optionally a project key name.
---

## cr3w-project-scanner

output: scan-results.md
progress: true

Scan the project and generate all CR3W configuration files.

Project to onboard: {task}

After scanning, generate all config files under the CR3W configs/ directory.
Register the project in .local/machine.projects.json if the user confirms.

## cr3w-workspace-resolver

progress: true

Verify the newly created project configuration works correctly.

Resolve the workspace for the project that was just onboarded.

Scan results:
{previous}

Check that:

1. The workspace.yaml is valid and paths resolve
2. The context.md is complete
3. The overlay files are in place
4. The project is registered in machine.projects.json

Report any issues found.
