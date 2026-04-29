# Implementation Plan

## Goal
Simplify Archon's configuration structure from customer-centric (3-level hierarchy: customer → project → repos) to project-centric (2-level: project → repos), making each project a self-contained configuration unit with optional customer metadata.

## Tasks

### Phase 1: Create New Project-Centric Configuration Structure

1. **Create new project workspace configurations**
   - File: `configs/nutrient-analysis/workspace.yaml`
   - Changes: Extract project data from `configs/cargill/workspace.yaml`, add new format with `project`, `customer` (optional), `base_path` using `{project_path}` placeholder
   - Acceptance: Project config contains only nutrient-analysis repos and project-specific settings

2. **Create galleon project configuration**
   - File: `configs/galleon/workspace.yaml`
   - Changes: Extract galleon project data from `configs/cargill/workspace.yaml`
   - Acceptance: Project config contains only galleon repos

3. **Create cds-shared project configuration**
   - File: `configs/cds-shared/workspace.yaml`
   - Changes: Extract CDS project data from `configs/cargill/workspace.yaml`, rename project to `cds-shared`
   - Acceptance: Project config contains shared library repos (CDS-CQRS, CDS-URF, etc.)

4. **Create unity project configuration**
   - File: `configs/unity/workspace.yaml`
   - Changes: Extract unity project data from `configs/cargill/workspace.yaml`
   - Acceptance: Project config contains only unity repos

5. **Create dairy-enteligen project configuration**
   - File: `configs/dairy-enteligen/workspace.yaml`
   - Changes: Extract dairy-enteligen project data from `configs/cargill/workspace.yaml`
   - Acceptance: Project config contains only dairy-enteligen repos

6. **Create na-integrations project configuration**
   - File: `configs/na-integrations/workspace.yaml`
   - Changes: Extract na-integrations project data from `configs/cargill/workspace.yaml`
   - Acceptance: Project config contains only na-integrations repos

7. **Create brewery-management project configuration**
   - File: `configs/brewery-management/workspace.yaml`
   - Changes: Extract brewery-management-system project data from `configs/angry-armada/workspace.yaml`, rename to `brewery-management`
   - Acceptance: Project config contains only brewery-management repos

8. **Create armada-shared project configuration**
   - File: `configs/armada-shared/workspace.yaml`
   - Changes: Extract shared project data from `configs/angry-armada/workspace.yaml`, rename to `armada-shared`
   - Acceptance: Project config contains shared library repos

9. **Split context documentation**
   - File: `configs/nutrient-analysis/context.md` (and others)
   - Changes: Extract relevant context sections from `configs/cargill/context.md` and `configs/angry-armada/context.md` to each project
   - Acceptance: Each project has focused context documentation

10. **Update template workspace configuration**
    - File: `configs/_template/workspace.yaml`
    - Changes: Replace customer-centric format with project-centric format using new schema
    - Acceptance: Template reflects new project-centric structure with `project`, optional `customer`, `base_path: "{project_path}"`

### Phase 2: Update Settings and Resolution

11. **Update settings structure**
    - File: `settings.yaml`
    - Changes: Change `paths.customers` to `paths.projects` in tracked defaults
    - Acceptance: New setting structure documented

12. **Update local settings template**
    - File: `settings.local.yaml.template`
    - Changes: Replace `customers:` section with `projects:` section, show flat list mapping projects to base paths
    - Acceptance: Template shows new structure with project-to-path mapping

13. **Update Igor's local settings**
    - File: `settings.local.yaml`
    - Changes: Convert `paths.customers` to `paths.projects` with flat mapping
    - Acceptance: All 8 projects mapped to correct base paths (6 Cargill projects → "C:\\Cargill", 2 Armada projects → "C:\\Armada")

14. **Update config resolver script**
    - File: `scripts/resolve-config.ps1`
    - Changes: Replace `-Customer` parameter with `-Project`, update path resolution to use `paths.projects[project]`, add `{project_path}` placeholder resolution
    - Acceptance: Script resolves project configs correctly, supports `-Project nutrient-analysis`

### Phase 3: Update Scripts

15. **Update weekly report generation script**
    - File: `scripts/generate-weekly-report.ps1`
    - Changes: Replace `-Customer` parameter with `-Project`, add optional `-Customer` filter to aggregate multiple projects
    - Acceptance: Can generate per-project reports and cross-project customer reports

16. **Update repo scanning script**
    - File: `scripts/scan-repos.ps1`
    - Changes: Replace `-Customer` parameter with `-Project`
    - Acceptance: Script scans repos for specified project

17. **Update Claude context script**
    - File: `scripts/claude-code-context.ps1`
    - Changes: Replace `-Customer` parameter with `-Project`
    - Acceptance: Script generates context for project repos

18. **Update Copilot CLI context script**
    - File: `scripts/copilot-cli-context.ps1`
    - Changes: Replace `-Customer` parameter with `-Project`
    - Acceptance: Script generates context for project repos

19. **Update validation script**
    - File: `scripts/validate-setup.ps1`
    - Changes: Update to validate per-project configs instead of customer configs
    - Acceptance: Script validates all project config directories and structure

### Phase 4: Update Agents

20. **Update investigator agent**
    - File: `.pi/agents/investigator.md`
    - Changes: Replace `{customer}` placeholder with `{project}` in setup instructions and prompts
    - Acceptance: Agent prompts reference projects instead of customers

21. **Update designer agent**
    - File: `.pi/agents/designer.md`
    - Changes: Replace customer references with project references
    - Acceptance: Agent works with project-centric structure

22. **Update jira-writer agent**
    - File: `.pi/agents/jira-writer.md`
    - Changes: Replace customer references with project references
    - Acceptance: Agent works with project-centric structure

23. **Update reporter agent**
    - File: `.pi/agents/reporter.md`
    - Changes: Replace customer references with project references, add capability to aggregate across projects for customer reports
    - Acceptance: Agent can generate both project and customer-level reports

24. **Update workspace-resolver agent**
    - File: `.pi/agents/workspace-resolver.md`
    - Changes: Update to resolve project-based configurations
    - Acceptance: Agent resolves project configs correctly

### Phase 5: Update Chains and Skills

25. **Update investigate-and-plan chain**
    - File: `.pi/agents/investigate-and-plan.chain.md`
    - Changes: Replace customer task templates with project task templates
    - Acceptance: Chain uses project-based task definitions

26. **Update weekly-report chain**
    - File: `.pi/agents/weekly-report.chain.md`
    - Changes: Update task templates to work with project-centric structure
    - Acceptance: Chain generates reports for projects

27. **Update workspace-integration skill**
    - File: `.pi/skills/workspace-integration/SKILL.md`
    - Changes: Update documentation to reflect project-centric approach
    - Acceptance: Skill documentation is accurate for new structure

28. **Update na-story-writer skill**
    - File: `.pi/skills/na-story-writer/SKILL.md`
    - Changes: Replace customer references with project references
    - Acceptance: Skill works with project-centric structure

### Phase 6: Update Documentation

29. **Update main README**
    - File: `README.md`
    - Changes: Update documentation to reflect project-centric configuration
    - Acceptance: README accurately describes new structure

30. **Update setup documentation**
    - File: `docs/setup.md`
    - Changes: Update setup instructions for project-centric configuration
    - Acceptance: Setup docs reflect new project mapping approach

31. **Update agent development documentation**
    - File: `docs/agent-development.md`
    - Changes: Update examples and patterns to use projects instead of customers
    - Acceptance: Documentation shows project-based agent development

32. **Update Claude code documentation**
    - File: `claude-code/README.md`
    - Changes: Update usage examples to reference projects
    - Acceptance: Examples use project-based commands

33. **Update Copilot CLI documentation**
    - File: `copilot-cli/README.md`
    - Changes: Update usage examples to reference projects
    - Acceptance: Examples use project-based commands

### Phase 7: Migration and Cleanup

34. **Mark old configs as deprecated**
    - File: `configs/cargill/workspace.yaml` and `configs/angry-armada/workspace.yaml`
    - Changes: Add deprecation notice at the top, recommend using project-specific configs
    - Acceptance: Clear migration guidance provided

35. **Add backward compatibility layer (temporary)**
    - File: `scripts/resolve-config.ps1`
    - Changes: Add warning when `-Customer` is used, provide migration guidance
    - Acceptance: Old usage shows deprecation warnings with clear upgrade path

36. **Validate all project configurations**
    - File: All new project configs
    - Changes: Run validation script against all project configs
    - Acceptance: All 8 project configs validate successfully

## Files to Modify

### New Configuration Files
- `configs/nutrient-analysis/workspace.yaml` - nutrient analysis project config
- `configs/nutrient-analysis/context.md` - project context
- `configs/galleon/workspace.yaml` - galleon project config
- `configs/galleon/context.md` - project context
- `configs/cds-shared/workspace.yaml` - shared CDS libraries config
- `configs/cds-shared/context.md` - project context
- `configs/unity/workspace.yaml` - unity project config
- `configs/unity/context.md` - project context
- `configs/dairy-enteligen/workspace.yaml` - dairy project config
- `configs/dairy-enteligen/context.md` - project context
- `configs/na-integrations/workspace.yaml` - integrations project config
- `configs/na-integrations/context.md` - project context
- `configs/brewery-management/workspace.yaml` - brewery management project config
- `configs/brewery-management/context.md` - project context
- `configs/armada-shared/workspace.yaml` - armada shared libraries config
- `configs/armada-shared/context.md` - project context

### Modified Configuration Files
- `configs/_template/workspace.yaml` - update to project-centric template
- `settings.yaml` - change customers to projects
- `settings.local.yaml.template` - update structure
- `settings.local.yaml` - convert customer mapping to project mapping

### Modified Scripts
- `scripts/resolve-config.ps1` - change Customer to Project parameter and logic
- `scripts/generate-weekly-report.ps1` - change to project-based with customer aggregation option
- `scripts/scan-repos.ps1` - change Customer to Project parameter
- `scripts/claude-code-context.ps1` - change Customer to Project parameter
- `scripts/copilot-cli-context.ps1` - change Customer to Project parameter
- `scripts/validate-setup.ps1` - update for project validation

### Modified Agents
- `.pi/agents/investigator.md` - replace customer with project references
- `.pi/agents/designer.md` - replace customer with project references
- `.pi/agents/jira-writer.md` - replace customer with project references
- `.pi/agents/reporter.md` - add project support with customer aggregation
- `.pi/agents/workspace-resolver.md` - update for project resolution

### Modified Chains and Skills
- `.pi/agents/investigate-and-plan.chain.md` - update task templates
- `.pi/agents/weekly-report.chain.md` - update task templates
- `.pi/skills/workspace-integration/SKILL.md` - update documentation
- `.pi/skills/na-story-writer/SKILL.md` - replace customer references

### Modified Documentation
- `README.md` - update for project-centric structure
- `docs/setup.md` - update setup instructions
- `docs/agent-development.md` - update examples
- `claude-code/README.md` - update usage examples
- `copilot-cli/README.md` - update usage examples

## New Files
- 8 new project workspace configurations (listed above)
- 8 new project context files (listed above)

## Dependencies

### Task Dependencies
- Tasks 2-8 depend on Task 1 (same pattern, different projects)
- Task 10 depends on completion of Tasks 1-8 (template should reflect finalized structure)
- Tasks 11-13 must be completed before Task 14 (settings structure must be in place for resolver)
- Phase 3 (Tasks 15-19) depends on Task 14 (scripts use resolve-config.ps1)
- Phase 4 (Tasks 20-24) can run in parallel after Phase 2
- Phase 5 (Tasks 25-28) depends on Phase 4 completion
- Phase 6 (Tasks 29-33) can run in parallel with other phases
- Phase 7 (Tasks 34-36) depends on all previous phases

### Script Dependencies
- All scripts depend on `resolve-config.ps1` changes
- Agent tasks depend on script parameter changes
- Documentation updates should happen after implementation

## Risks

### High Risk
1. **Weekly report backward compatibility**: Current weekly reports work per-customer. Need to design how to generate customer-level reports that aggregate multiple projects without breaking existing workflows.

2. **Shared dependencies complexity**: CDS-shared is used by multiple projects but lives in the same base path. Need to ensure `shared_dependencies` references work correctly and don't create circular dependencies.

3. **Obsidian folder structure mismatch**: Current Obsidian paths use customer-based folders (`Customers/Cargill`). Moving to project-centric configs might break existing note organization unless destination paths are carefully mapped.

### Medium Risk
4. **Multiple projects sharing base_path**: Six Cargill projects all map to `C:\Cargill`. Need to ensure `{project_path}` resolution works correctly when multiple projects share the same physical directory.

5. **Agent prompt context switches**: Agents currently expect customer context. Switching to project context might require prompt adjustments to maintain the same level of understanding about cross-project relationships.

6. **Script parameter validation**: Need to ensure all scripts properly validate project names and provide clear error messages when projects don't exist.

### Low Risk  
7. **Case sensitivity in project names**: Current customer names use lowercase. Project names might introduce case sensitivity issues across Windows/PowerShell and need consistent handling.

8. **Migration timing**: Old customer-based configs should be kept until all teams have migrated to avoid workflow disruptions.

### Validation Requirements
- Test all scripts with new project parameters on Igor's machine before rolling out
- Verify Obsidian integration still works with new folder paths
- Confirm JIRA project mappings work correctly in new structure
- Test weekly report generation for both single-project and cross-project scenarios
- Validate that shared library references work correctly (cds-shared)

### Clarifications Needed
- **Weekly report scope**: Should the default be per-project or per-customer? How should cross-project customer reports be triggered?
- **Obsidian organization**: Should we maintain customer-based folder structure in Obsidian or move to project-based? This affects `destinations.obsidian.base` in configs.
- **Shared library versioning**: How should projects reference specific versions of shared libraries, or is git branch/tag sufficient?
- **Legacy config cleanup**: When is it safe to delete the old customer-based configs? Need migration timeline.