# Implementation Plan

## Goal
Add a release notes generator agent to the Archon toolkit that creates polished release notes by scanning git commits across all repos in a project and formatting them into manager-readable prose.

## Tasks

1. **Create release-notes agent**
   - File: `.pi/agents/release-notes.md`
   - Changes: New Pi agent that accepts tag-to-tag, date range, latest tag, or sprint-based input
   - Acceptance: Agent processes all input formats and generates formatted output

2. **Enhance git parsing scripts with tag detection**
   - File: `scripts/parse-git-tickets.ps1`
   - Changes: Add `-TagBased` parameter and functions to detect latest tags using `git tag --sort=-v:refname`
   - Acceptance: Script can return recent tags and commits between tags

3. **Create release notes template documentation**
   - File: `templates/release-notes.md`
   - Changes: Document the release notes format including frontmatter, sections, and style guidelines
   - Acceptance: Template clearly shows expected output format with examples

4. **Update settings.yaml with releases configuration**
   - File: `settings.yaml`
   - Changes: Add `releases_subfolder: "Releases"` to daily_workflow section
   - Acceptance: Configuration allows customization of Releases folder name

5. **Update project workspace configurations**
   - File: `configs/*/workspace.yaml` (8 projects: galleon, dairy-enteligen, cds-shared, etc.)
   - Changes: Ensure all projects have `releases: "Releases"` in destinations.obsidian section (nutrient-analysis already has it)
   - Acceptance: All projects support release notes output

6. **Create tag detection helper script**
   - File: `scripts/get-git-tags.ps1`
   - Changes: New script to detect version patterns and return recent tags for a repo
   - Acceptance: Script identifies semver, date-based, and custom tag patterns

7. **Update README.md with release-notes agent documentation**
   - File: `README.md`
   - Changes: Add release-notes to agents table and usage examples in Quick Start
   - Acceptance: Users can discover and understand the agent

8. **Update setup documentation**
   - File: `docs/setup.md`
   - Changes: Add release notes section explaining the Releases/ folder requirement
   - Acceptance: Setup guide covers release notes prerequisites

9. **Validate existing Obsidian vault structure**
   - File: `scripts/validate-setup.ps1`
   - Changes: Add check for Releases/ folder existence (or auto-creation guidance)
   - Acceptance: Validation warns about missing Releases folders

## Files to Modify

- `scripts/parse-git-tickets.ps1` - Add tag-based parsing support
- `settings.yaml` - Add releases_subfolder to daily_workflow
- `configs/galleon/workspace.yaml` - Add releases destination
- `configs/dairy-enteligen/workspace.yaml` - Add releases destination  
- `configs/cds-shared/workspace.yaml` - Add releases destination
- `configs/unity/workspace.yaml` - Add releases destination
- `configs/na-integrations/workspace.yaml` - Add releases destination
- `configs/brewery-management/workspace.yaml` - Add releases destination
- `configs/armada-shared/workspace.yaml` - Add releases destination
- `configs/angry-armada/workspace.yaml` - Add releases destination
- `README.md` - Add release-notes agent documentation
- `docs/setup.md` - Add release notes setup section
- `scripts/validate-setup.ps1` - Add releases folder validation

## New Files

- `.pi/agents/release-notes.md` - Release notes generator agent
- `templates/release-notes.md` - Release notes format documentation
- `scripts/get-git-tags.ps1` - Tag detection utility script

## Dependencies

1. **Task 2** (git script enhancement) must complete before **Task 1** (agent creation)
2. **Task 6** (tag detection script) must complete before **Task 1** (agent creation)
3. **Task 4** (settings update) should complete before **Task 1** (agent creation)
4. **Tasks 7-9** (documentation) can be done in parallel after **Task 1** completes
5. **Task 5** (workspace configs) can be done in parallel with other tasks

## Risks

1. **Tag pattern variations**: Different projects may use different versioning schemes (semver, date-based, custom). The tag detection script needs to be robust enough to handle multiple patterns.

2. **Obsidian vault folder structure**: Some projects may not have Releases/ folders yet. The agent needs to handle missing folders gracefully or provide clear setup instructions.

3. **Multi-repo complexity**: Projects have different numbers of repos (NA has 4, others may have different counts). The aggregation logic needs to handle varying repo structures.

4. **Commit categorization accuracy**: The algorithm for categorizing commits into Features/Bug Fixes/Improvements may need tuning based on actual commit message patterns.

5. **Date range edge cases**: Sprint-based and "latest release" modes need careful date calculation to avoid missing commits or including duplicates.

6. **Prose quality consistency**: Ensuring the generated prose matches the quality and style of weekly-status reports requires careful prompt engineering and may need iteration.

7. **Version detection across repos**: Different repos in a project may have different versioning schemes or release cadences, requiring careful handling of version resolution.

8. **Performance with large repositories**: Git log parsing across multiple repos with extensive history could be slow. May need optimization or caching strategies.