# Implementation Plan: Daily/Weekly Workflow Automation

## Goal
Add 3 new agents (daily-log, weekly-synthesis, weekly-status) and 2 chains (daily-standup, end-of-week) to provide automated daily engineering logs and weekly status reports with ticket ID parsing from git commits.

## Tasks

### Phase 1: Foundation & Configuration (Tasks 1-6)

1. **Add task_management section to workspace.yaml files**
   - Files: All workspace.yaml files in `configs/*/workspace.yaml`
   - Changes: Add task_management section with tool, project_key, base_url
   - Acceptance: All 8+ project configs have task_management section, following existing jira section pattern

2. **Update settings.yaml with daily_workflow defaults**
   - File: `settings.yaml`
   - Changes: Add daily_workflow section with default_scope, daily_projects, folder paths
   - Acceptance: New section matches existing structure (paths, git, defaults, etc.)

3. **Update settings.local.yaml.template for future token support**
   - File: `settings.local.yaml.template`
   - Changes: Add commented token placeholders for jira/azure-devops/github
   - Acceptance: Follows existing comment pattern, tokens section is clearly for future use

4. **Create parse-git-tickets.ps1 utility script**
   - File: `scripts/parse-git-tickets.ps1`
   - Changes: PowerShell script that scans git logs and extracts ticket IDs using project_key patterns
   - Acceptance: Can be called with repo path, date range, returns structured ticket data

5. **Create daily-log.md template**
   - File: `templates/daily-log.md`
   - Changes: Template matching format from task description with frontmatter
   - Acceptance: Follows existing template pattern (weekly-report.md), includes git commands

6. **Create weekly-synthesis.md template**
   - File: `templates/weekly-synthesis.md`  
   - Changes: Template for aggregating daily logs into weekly personal summary
   - Acceptance: Follows template format, includes aggregation instructions

### Phase 2: Core Agents (Tasks 7-9)

7. **Create daily-log agent**
   - File: `.pi/agents/daily-log.md`
   - Changes: Agent that generates daily engineering logs with git activity and ticket parsing
   - Acceptance: Can take project name/date inputs, outputs to Obsidian Daily Notes folder, follows existing agent patterns

8. **Create weekly-status agent**
   - File: `.pi/agents/weekly-status.md`
   - Changes: Agent for manager-facing status reports per project
   - Acceptance: Can take project/week inputs, outputs to project's Weekly Status folder, includes team activity

9. **Create weekly-synthesis agent** 
   - File: `.pi/agents/weekly-synthesis.md`
   - Changes: Agent that compiles daily logs into personal weekly summary
   - Acceptance: Reads daily log files from Obsidian, produces synthesis in Weekly Synthesis folder

### Phase 3: Workflow Chains (Tasks 10-11)

10. **Create daily-standup chain**
    - File: `.pi/agents/daily-standup.chain.md`
    - Changes: Chain that runs workspace-resolver → daily-log
    - Acceptance: Follows existing chain pattern (weekly-report.chain.md), passes context correctly

11. **Create end-of-week chain**
    - File: `.pi/agents/end-of-week.chain.md`
    - Changes: Chain that runs workspace-resolver → weekly-status → weekly-synthesis
    - Acceptance: Generates both manager reports and personal synthesis

### Phase 4: Templates & Documentation (Tasks 12-15)

12. **Create weekly-status.md template**
    - File: `templates/weekly-status.md`
    - Changes: Template for manager-facing status reports
    - Acceptance: Follows template format, includes team activity table

13. **Update README.md with new agents/chains**
    - File: `README.md`
    - Changes: Add daily-log, weekly-synthesis, weekly-status to agents table; add chains to chains table
    - Acceptance: Follows existing table format and descriptions

14. **Update docs/setup.md**
    - File: `docs/setup.md`
    - Changes: Add daily workflow configuration section
    - Acceptance: Documents task_management and daily_workflow settings

15. **Update scripts/validate-setup.ps1**
    - File: `scripts/validate-setup.ps1`
    - Changes: Add validation for task_management config and daily_workflow settings
    - Acceptance: Checks for required fields, warns on missing config

## Files to Modify

### Configuration Files
- `configs/nutrient-analysis/workspace.yaml` - add task_management (tool: jira, project_key: NA)
- `configs/galleon/workspace.yaml` - add task_management (tool: jira, project_key: GAL)
- `configs/cds-shared/workspace.yaml` - add task_management (tool: jira, project_key: CDS)
- `configs/unity/workspace.yaml` - add task_management (tool: jira, project_key: UNI)
- `configs/dairy-enteligen/workspace.yaml` - add task_management (tool: azure-devops)
- `configs/na-integrations/workspace.yaml` - add task_management (tool: jira, project_key: NA)
- `configs/brewery-management/workspace.yaml` - add task_management (tool: github)
- `configs/armada-shared/workspace.yaml` - add task_management (tool: none)
- `configs/_template/workspace.yaml` - add task_management template section
- `settings.yaml` - add daily_workflow section
- `settings.local.yaml.template` - add future token placeholders

### Documentation & Validation
- `README.md` - add agents/chains to tables
- `docs/setup.md` - add daily workflow configuration docs
- `scripts/validate-setup.ps1` - add config validation

## New Files

### Agent Files
- `.pi/agents/daily-log.md` - generates daily engineering logs with git activity
- `.pi/agents/weekly-synthesis.md` - compiles daily logs into weekly personal summary  
- `.pi/agents/weekly-status.md` - generates manager-facing weekly status per project

### Chain Files
- `.pi/agents/daily-standup.chain.md` - workspace-resolver → daily-log
- `.pi/agents/end-of-week.chain.md` - workspace-resolver → weekly-status → weekly-synthesis

### Template Files
- `templates/daily-log.md` - daily log format with frontmatter and git commands
- `templates/weekly-synthesis.md` - weekly synthesis format for personal summary
- `templates/weekly-status.md` - weekly status format for manager reports

### Script Files
- `scripts/parse-git-tickets.ps1` - utility to extract ticket IDs from git logs using project patterns

## Dependencies

- Task 4 (parse-git-tickets.ps1) depends on Tasks 1-2 (config changes)
- Tasks 7-9 (agents) depend on Tasks 1-6 (foundation)
- Tasks 10-11 (chains) depend on Tasks 7-9 (agents must exist first)
- Task 9 (weekly-synthesis) depends on Task 7 (daily-log output format)
- Tasks 13-15 (documentation) depend on all agents/chains being created

## Risks

1. **Obsidian path configuration** - Daily logs go to central folder while weekly status goes to per-project folders. Need to validate both `daily_notes_folder` and project-specific `destinations.obsidian` paths work.

2. **Ticket ID parsing accuracy** - Git commit message patterns vary by team. The regex patterns in parse-git-tickets.ps1 may need adjustment based on actual commit message formats.

3. **Date range calculations** - PowerShell date handling for week boundaries (Monday-Sunday) needs to be consistent across agents, especially for week-to-date vs full week scenarios.

4. **File collision handling** - Daily logs are single file per day across all projects. Need to handle multiple runs on same day (append vs overwrite) and concurrent project activity.

5. **Settings validation** - Need explicit validation that `daily_workflow.daily_notes_folder` path exists and is writable, and that project-specific Obsidian destinations are configured correctly.

6. **Git author filtering** - The "scope=me vs scope=team" functionality needs to handle cases where git.author is not set or doesn't match actual git log authors.

7. **Empty activity handling** - Agents should gracefully handle days/weeks with no git activity rather than producing empty or malformed reports.

8. **Task management tool variations** - Phase 1 only supports git-based parsing, but config structure should accommodate future API integration without breaking changes.