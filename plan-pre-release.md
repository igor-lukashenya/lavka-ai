# Implementation Plan

## Goal
Add a pre-release workflow to CR3W that audits dependencies and generates go/no-go readiness reports.

## Tasks

1. **Create dependency-check agent**
   - File: `.pi/agents/dependency-check.md`
   - Changes: New agent that audits package dependencies for vulnerabilities and outdated versions
   - Acceptance: Agent resolves project config, detects .NET/Node repos, runs appropriate audit commands, summarizes dependency health

2. **Create readiness-report agent**
   - File: `.pi/agents/readiness-report.md`
   - Changes: New agent that aggregates validation results into a Go/No-Go readiness report
   - Acceptance: Agent takes chain input, categorizes findings, determines status, saves to Obsidian

3. **Create pre-release chain**
   - File: `.pi/agents/pre-release.chain.md`
   - Changes: Chain that connects workspace-resolver → review-checklist → dependency-check → release-notes → readiness-report
   - Acceptance: Chain passes data between steps via {previous} variable, handles version/tag info

4. **Create readiness-report template**
   - File: `templates/readiness-report.md`
   - Changes: Documentation template with format specification and output location
   - Acceptance: Template matches the format specified in requirements

5. **Update README.md agent and chain tables**
   - File: `README.md`
   - Changes: Add dependency-check and readiness-report to agents table, add pre-release to chains table, add Pre-Release section
   - Acceptance: Tables are updated with new entries, new section explains pre-release workflow

6. **Update setup documentation**
   - File: `docs/setup.md`
   - Changes: Add pre-release usage section explaining input format and workflow
   - Acceptance: Clear documentation on how to use pre-release workflow

7. **Update agent development documentation**
   - File: `docs/agent-development.md`
   - Changes: Add readiness-report.md to templates table
   - Acceptance: Template is listed in the templates section

## Files to Modify
- `README.md` - add agents/chains to tables, add Pre-Release section
- `docs/setup.md` - add pre-release usage section
- `docs/agent-development.md` - add template to templates table

## New Files
- `.pi/agents/dependency-check.md` - dependency audit agent
- `.pi/agents/readiness-report.md` - readiness report generator agent  
- `.pi/agents/pre-release.chain.md` - pre-release workflow chain
- `templates/readiness-report.md` - template documentation

## Dependencies
1. Task 1 (dependency-check) has no dependencies
2. Task 2 (readiness-report) has no dependencies  
3. Task 3 (pre-release chain) depends on tasks 1 and 2 being complete
4. Task 4 (template) has no dependencies
5. Tasks 5-7 (documentation updates) depend on tasks 1-4 being complete

## Risks

1. **Dependency audit tools availability**: dependency-check agent should handle gracefully if dotnet/npm commands are not available or fail
2. **Status determination logic**: readiness-report agent needs clear rules for determining GO/CONDITIONAL/NO-GO status based on findings
3. **Cross-repo consistency**: dependency-check needs robust logic for detecting version mismatches across repos in a project
4. **Output location**: readiness-report agent must correctly resolve vault path and create Releases/ directory if it doesn't exist
5. **Chain data passing**: pre-release chain must properly pass version/tag information through all steps via {task} variable
6. **Agent count validation**: scripts/validate-setup.ps1 automatically counts agents, but should verify it handles the new agents correctly

## Implementation Notes

- **dependency-check agent**: Should detect project types (.NET vs Node) by looking for .csproj/.sln vs package.json files
- **readiness-report agent**: Status logic should be: any ❌ findings = NO-GO, any ⚠️ findings = CONDITIONAL, all ✅ = GO
- **pre-release chain**: Input format should be "{project}, from {old_version} to {new_version}" 
- **Error handling**: All agents should handle missing files/commands gracefully and report issues rather than failing
- **Output consistency**: readiness-report should use same Obsidian frontmatter patterns as other agents (release-notes, review-checklist)