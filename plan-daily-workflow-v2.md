# Implementation Plan

## Goal
Add daily/weekly workflow automation to Archon with 3 new agents and 2 chains that generate daily logs, manager status reports, and personal weekly synthesis from git activity across all projects.

## Tasks

### Phase 1: Utility Script
1. **Create git parsing script**
   - File: `scripts/parse-git-tickets.ps1`
   - Changes: New PowerShell script that scans git repos for commits, extracts ticket IDs from commit messages, groups by ticket, supports author filtering
   - Acceptance: Can run `parse-git-tickets.ps1 -Path "C:\repos\someproject" -StartDate "2026-04-22" -EndDate "2026-04-28" -AuthorFilter "igor" -TicketPattern "NA-\d+"` and get structured JSON output with tickets[], commits[], authors[]

### Phase 2: Agent Implementation
2. **Create daily-log agent**
   - File: `.pi/agents/daily-log.md`
   - Changes: New agent that uses workspace-resolver output + parse-git-tickets.ps1 to generate daily engineering logs per project in Obsidian format
   - Acceptance: Can run `/run daily-log "Project: nutrient-analysis, date: 2026-04-29, scope: me"` and generate daily log file in correct Obsidian folder

3. **Create weekly-status agent**
   - File: `.pi/agents/weekly-status.md`
   - Changes: New agent that generates manager-facing weekly status reports matching existing format (bullet points with bold feature names, polished prose)
   - Acceptance: Can run `/run weekly-status "Project: nutrient-analysis, week: last week"` and generate status report matching existing "NA Weekly Report 2026-04-24.md" format

4. **Create weekly-synthesis agent**
   - File: `.pi/agents/weekly-synthesis.md`
   - Changes: New agent that reads multiple daily logs across projects and compiles personal cross-project weekly summary
   - Acceptance: Can run `/run weekly-synthesis "week: last week"` and generate synthesis from all daily logs for that week

### Phase 3: Chain Implementation
5. **Create daily-standup chain**
   - File: `.pi/agents/daily-standup.chain.md`
   - Changes: Chain that resolves all active project configs and generates daily logs for each project with git activity
   - Acceptance: Can run `/run daily-standup` and get daily logs for all active projects

6. **Create end-of-week chain**
   - File: `.pi/agents/end-of-week.chain.md`
   - Changes: Chain that generates weekly status reports for all projects, then compiles weekly synthesis
   - Acceptance: Can run `/run end-of-week` and get both manager status reports and personal synthesis

### Phase 4: Template Implementation
7. **Create daily-log template**
   - File: `templates/daily-log.md`
   - Changes: Template documenting daily log format with frontmatter, Git Activity section, Manual Notes section
   - Acceptance: Template matches format specified in task requirements

8. **Create weekly-status template**
   - File: `templates/weekly-status.md`
   - Changes: Template documenting manager status report format (bullet list, bold features, no frontmatter)
   - Acceptance: Template matches existing "NA Weekly Report 2026-04-24.md" format exactly

9. **Create weekly-synthesis template**
   - File: `templates/weekly-synthesis.md`
   - Changes: Template documenting personal synthesis format with cross-project summary
   - Acceptance: Template shows frontmatter and structure for aggregating weekly activity

### Phase 5: Configuration Updates
10. **Add task_management section to all project workspace.yaml files**
    - Files: `configs/nutrient-analysis/workspace.yaml`, `configs/galleon/workspace.yaml`, `configs/cds-shared/workspace.yaml`, `configs/unity/workspace.yaml`, `configs/dairy-enteligen/workspace.yaml`, `configs/na-integrations/workspace.yaml`, `configs/brewery-management/workspace.yaml`, `configs/armada-shared/workspace.yaml`
    - Changes: Add task_management section with tool, project_key, status_prefix, base_url per project requirements
    - Acceptance: Each project has correct task_management config matching their task system (Jira/Azure DevOps/GitHub/none)

11. **Update workspace template**
    - File: `configs/_template/workspace.yaml`
    - Changes: Add commented task_management section with examples
    - Acceptance: New projects will inherit task_management structure

12. **Add daily_workflow section to settings**
    - File: `settings.yaml`
    - Changes: Add daily_workflow section with default_scope and subfolder names
    - Acceptance: Settings include daily_workflow.default_scope: "me" and subfolder configurations

13. **Update settings template**
    - File: `settings.local.yaml.template`
    - Changes: Add commented daily_workflow section if needed
    - Acceptance: Local settings template includes daily workflow options

### Phase 6: Documentation Updates
14. **Update README agent/chain tables**
    - File: `README.md`
    - Changes: Add daily-log, weekly-status, weekly-synthesis agents and daily-standup, end-of-week chains to existing tables
    - Acceptance: All new agents and chains appear in README with descriptions

15. **Add daily workflow setup docs**
    - File: `docs/setup.md`
    - Changes: Add section explaining daily workflow configuration, task_management setup per project
    - Acceptance: Setup docs explain how to configure task_management for new projects

### Phase 7: Validation
16. **Update validation script**
    - File: `scripts/validate-setup.ps1`
    - Changes: Add checks for task_management section in project configs, daily_workflow in settings
    - Acceptance: validate-setup.ps1 reports missing task_management configurations and warns about incomplete daily workflow setup

## Files to Modify
- `configs/nutrient-analysis/workspace.yaml` - add task_management (tool=jira, project_key=NA, status_prefix=NA, base_url)
- `configs/galleon/workspace.yaml` - add task_management (tool=jira, project_key=GAL, status_prefix=GAL, base_url)
- `configs/cds-shared/workspace.yaml` - add task_management (tool=jira, project_key=CDS, status_prefix=CDS, base_url)
- `configs/unity/workspace.yaml` - add task_management (tool=jira, project_key=UNI, status_prefix=UNI, base_url)
- `configs/dairy-enteligen/workspace.yaml` - add task_management (tool=azure-devops, project_key=DE, status_prefix=DE)
- `configs/na-integrations/workspace.yaml` - add task_management (tool=jira, project_key=NA, status_prefix=NA, base_url)
- `configs/brewery-management/workspace.yaml` - add task_management (tool=github, project_key=BMS, status_prefix=BMS)
- `configs/armada-shared/workspace.yaml` - add task_management (tool=none)
- `configs/_template/workspace.yaml` - add commented task_management section
- `settings.yaml` - add daily_workflow section
- `settings.local.yaml.template` - add commented daily_workflow if needed
- `README.md` - add new agents/chains to tables
- `docs/setup.md` - add daily workflow configuration section
- `scripts/validate-setup.ps1` - add task_management and daily_workflow validation

## New Files
- `scripts/parse-git-tickets.ps1` - utility script for parsing git commits and extracting ticket information
- `.pi/agents/daily-log.md` - agent for generating daily engineering logs per project
- `.pi/agents/weekly-status.md` - agent for generating manager-facing weekly status reports
- `.pi/agents/weekly-synthesis.md` - agent for compiling personal cross-project weekly summaries
- `.pi/agents/daily-standup.chain.md` - chain for morning daily log generation across all active projects
- `.pi/agents/end-of-week.chain.md` - chain for Friday status reports and synthesis
- `templates/daily-log.md` - template documentation for daily log format
- `templates/weekly-status.md` - template documentation for manager status report format
- `templates/weekly-synthesis.md` - template documentation for personal synthesis format

## Dependencies
1. Task 1 (parse-git-tickets script) must complete before tasks 2-4 (agents) since agents depend on the script
2. Tasks 2-4 (agents) must complete before tasks 5-6 (chains) since chains compose the agents
3. Task 10 (workspace.yaml updates) should complete before testing chains that need task_management config
4. Task 12 (settings updates) should complete before testing agents that use daily_workflow settings
5. Tasks 7-9 (templates) can be done in parallel with agent implementation
6. Tasks 14-16 (documentation/validation) should be done last after core functionality is working

## Risks
1. **Obsidian path mapping complexity**: The vault folder names don't always match config names (e.g., "dairy-enteligen" config → "DE" vault folder). Must ensure destinations.obsidian.base is correctly used for path resolution.

2. **Weekly status format precision**: The existing format is very specific (bullet list, bold features, polished prose, no frontmatter). The weekly-status agent must match this exactly to maintain consistency with manually written reports.

3. **Git parsing robustness**: The parse-git-tickets script needs to handle various commit message formats across different teams and projects. Should validate with actual commit history before deploying.

4. **Multi-project daily logs**: When generating daily logs "for all projects", need clear logic for which projects to include (only those with git activity? all configured projects?). Need to handle projects with no activity gracefully.

5. **Date range calculations**: Weekly and daily date calculations need to handle edge cases like week boundaries, weekends, and different week start preferences.

6. **Task ID pattern variations**: Different projects use different ticket ID formats (NA-123, GAL-456, DE work items, GitHub issues). The ticket parsing must be flexible enough to handle all formats while avoiding false positives.

7. **File collision handling**: Multiple runs of daily-log for the same date should either overwrite cleanly or append appropriately. Need clear strategy for incremental updates vs full regeneration.

8. **Configuration validation**: Need thorough validation that task_management sections are correctly configured for each project type (Jira URL required for Jira projects, etc.).