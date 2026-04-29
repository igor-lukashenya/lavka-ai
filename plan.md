# Implementation Plan

## Goal
Transform Archon into a fully portable, pi-compatible AI engineering command center with machine-agnostic configuration and standardized agent integration.

## Tasks

### Phase 1: Settings & Configuration System

1. **Create portable settings architecture**
   - File: `settings.yaml` (new)
   - Changes: Create tracked defaults with documentation and placeholder examples
   - Acceptance: Contains default paths using `~` and relative paths, no hardcoded values

2. **Create local settings template**
   - File: `settings.local.yaml.template` (new)  
   - Changes: Machine-specific override template with Windows/Mac examples
   - Acceptance: User can copy and customize for their machine

3. **Create settings resolver utility**
   - File: `scripts/resolve-config.ps1` (new)
   - Changes: PowerShell utility to merge settings.yaml + settings.local.yaml + environment variables
   - Acceptance: Outputs resolved configuration for any given customer/context

4. **Update workspace configs to use placeholders**
   - File: `configs/_template/workspace.yaml`
   - Changes: Replace hardcoded paths with `{vault_path}`, `{customer_base}`, etc.
   - Acceptance: No absolute paths remain, only placeholders

5. **Convert Cargill config to use placeholders**
   - File: `configs/cargill/workspace.yaml`
   - Changes: Replace `C:\Cargill` and `C:\Users\...` with placeholders
   - Acceptance: Config works with settings resolver, no hardcoded paths

6. **Convert Angry Armada config to use placeholders**
   - File: `configs/angry-armada/workspace.yaml`
   - Changes: Replace hardcoded paths with placeholders
   - Acceptance: Config works with settings resolver, no hardcoded paths

### Phase 2: Pi Integration Structure

7. **Create pi directory structure**
   - File: `.pi/settings.json` (new)
   - Changes: Project-level pi configuration with github-copilot provider
   - Acceptance: Pi recognizes project and loads settings

8. **Create feature investigation agent**
   - File: `.pi/agents/investigator.md` (new)
   - Changes: Convert skills/investigate-feature to pi agent with YAML frontmatter
   - Acceptance: Can run `/run investigator` to investigate features

9. **Create feature design agent**
   - File: `.pi/agents/designer.md` (new)
   - Changes: Convert skills/design-feature to pi agent format
   - Acceptance: Can run `/run designer` to create architecture designs

10. **Create Jira ticket writer agent**
    - File: `.pi/agents/jira-writer.md` (new)
    - Changes: Convert skills/write-jira-ticket to pi agent format
    - Acceptance: Can run `/run jira-writer` to generate tickets

11. **Create weekly reporter agent**
    - File: `.pi/agents/reporter.md` (new)
    - Changes: Convert skills/weekly-report to pi agent format
    - Acceptance: Can run `/run reporter` to generate weekly reports

12. **Create workspace resolver agent**
    - File: `.pi/agents/workspace-resolver.md` (new)
    - Changes: Agent that reads and resolves workspace configs for other agents
    - Acceptance: Other agents can use this to understand project structure

### Phase 3: Skills Consolidation & Migration

13. **Migrate na-story-writer to standard location**
    - File: `.pi/skills/na-story-writer/` (new)
    - Changes: Move from `.github/skills/` and make pi-compatible
    - Acceptance: Skill is in standard location and pi-compatible

14. **Convert skills to reference external templates**
    - File: `.pi/skills/*/skill.md` (new)
    - Changes: Move prompt content from skills/README.md to reusable skill files
    - Acceptance: Skills reference templates/ directory for consistent prompts

15. **Consolidate prompts into templates**
    - File: `templates/prompts/` (new)
    - Changes: Merge content from prompts/ and skills/ into single template system
    - Acceptance: No duplication, single source of truth for each prompt type

16. **Create skill reference system**
    - File: `.pi/skills/workspace-integration/skill.md` (new)
    - Changes: Skill that handles workspace.yaml resolution and placeholder replacement
    - Acceptance: All other skills can reference workspace configs consistently

### Phase 4: Agent Chaining & Workflows

17. **Create investigation workflow chain**
    - File: `.pi/agents/investigate-workflow.chain.md` (new)
    - Changes: Chain investigator → designer → jira-writer for feature development
    - Acceptance: Can run complete investigation-to-ticket workflow

18. **Create weekly reporting workflow chain**
    - File: `.pi/agents/weekly-workflow.chain.md` (new)  
    - Changes: Chain repo scanning → status compilation → Obsidian output
    - Acceptance: Can generate weekly reports from git history

### Phase 5: Documentation & Validation

19. **Update main README**
    - File: `README.md`
    - Changes: Document new pi integration, settings system, and agent usage
    - Acceptance: Clear setup instructions for new machines

20. **Create setup guide**
    - File: `docs/setup.md` (new)
    - Changes: Step-by-step guide for cloning to new machine and configuring
    - Acceptance: Someone can follow guide and have working setup

21. **Create agent development guide**
    - File: `docs/agent-development.md` (new)
    - Changes: How to create new agents, skills, and maintain consistency
    - Acceptance: Clear guidelines for extending Archon

22. **Create migration validation script**
    - File: `scripts/validate-setup.ps1` (new)
    - Changes: Script to validate configuration resolution and agent functionality
    - Acceptance: Reports any configuration issues or missing dependencies

### Phase 6: Backward Compatibility

23. **Create Claude Code integration script**
    - File: `scripts/claude-code-context.ps1` (new)
    - Changes: Generate context files for Claude Code from resolved workspace configs
    - Acceptance: Claude Code continues to work with new system

24. **Create Copilot CLI integration script**
    - File: `scripts/copilot-cli-context.ps1` (new)
    - Changes: Generate context files for Copilot CLI from resolved workspace configs
    - Acceptance: Copilot CLI continues to work with new system

25. **Update existing PowerShell scripts**
    - File: `scripts/generate-weekly-report.ps1`
    - Changes: Use settings resolver instead of hardcoded paths
    - Acceptance: Script works with new configuration system

26. **Update repo scanning script**
    - File: `scripts/scan-repos.ps1`
    - Changes: Use settings resolver instead of hardcoded paths
    - Acceptance: Script works with new configuration system

## Files to Modify

### New Files
- `settings.yaml` - Default portable configuration
- `settings.local.yaml.template` - Local override template
- `.pi/settings.json` - Pi project configuration
- `.pi/agents/investigator.md` - Feature investigation agent
- `.pi/agents/designer.md` - Architecture design agent
- `.pi/agents/jira-writer.md` - Jira ticket generation agent
- `.pi/agents/reporter.md` - Weekly reporting agent
- `.pi/agents/workspace-resolver.md` - Configuration resolution agent
- `.pi/agents/investigate-workflow.chain.md` - Investigation workflow
- `.pi/agents/weekly-workflow.chain.md` - Weekly reporting workflow
- `.pi/skills/na-story-writer/skill.md` - Migrated skill
- `.pi/skills/workspace-integration/skill.md` - Workspace resolution skill
- `templates/prompts/` - Consolidated prompt templates
- `scripts/resolve-config.ps1` - Configuration resolver
- `scripts/validate-setup.ps1` - Setup validation
- `scripts/claude-code-context.ps1` - Claude Code integration
- `scripts/copilot-cli-context.ps1` - Copilot CLI integration
- `docs/setup.md` - Setup guide
- `docs/agent-development.md` - Development guide

### Modified Files
- `configs/_template/workspace.yaml` - Add placeholders
- `configs/cargill/workspace.yaml` - Replace hardcoded paths
- `configs/angry-armada/workspace.yaml` - Replace hardcoded paths
- `scripts/generate-weekly-report.ps1` - Use config resolver
- `scripts/scan-repos.ps1` - Use config resolver
- `README.md` - Document new pi integration
- `.gitignore` - Ensure settings.local.yaml is ignored

### Deprecated Locations
- `skills/*/README.md` - Content moved to .pi/skills/ and templates/
- `prompts/*.md` - Content moved to templates/prompts/
- `.github/skills/na-story-writer/` - Moved to .pi/skills/

## Dependencies

- Task 3 (settings resolver) must complete before tasks 4-6 (workspace config updates)
- Tasks 7-12 (pi structure and agents) must complete before task 17-18 (chains)  
- Task 15 (template consolidation) should complete before tasks 8-12 (agent creation)
- Tasks 1-3 (settings system) must complete before tasks 23-26 (backward compatibility)
- Task 22 (validation script) depends on tasks 1-3 (settings system) and 7-12 (pi structure)

## Risks

### Configuration Resolution Complexity
The placeholder resolution system needs to handle:
- Windows vs Unix path separators
- Environment variable expansion (`%USERPROFILE%` vs `$HOME`)
- Nested placeholder resolution
- Missing local settings graceful fallback

**Mitigation**: Create comprehensive test cases and validation script

### Agent Model Compatibility  
Pi agents require specific model access (claude-sonnet-4) and the user is on github-copilot provider.

**Mitigation**: Verify model availability in .pi/settings.json and document fallback options

### Backward Compatibility Breaks
Existing Claude Code and Copilot CLI workflows might break if workspace configs change format significantly.

**Mitigation**: Maintain config transformation scripts and test both old and new workflows

### Skills vs Templates Confusion
Users might be confused by moving from skills/prompts/ to .pi/skills/ and templates/ structure.

**Mitigation**: Clear documentation and migration guide showing before/after structure

### Cross-Platform Path Handling
Windows-specific paths in configs may not resolve correctly on other platforms.

**Mitigation**: Use PowerShell Core (cross-platform) and test path resolution on multiple OS

### Pi Agent Performance  
Complex workspace resolution in every agent call could slow down workflows.

**Mitigation**: Cache resolved configs and only re-resolve when files change

## Validation Criteria

- Settings resolver correctly merges all configuration layers
- All agents can run via `/run {agent-name}` with proper workspace context
- Existing PowerShell scripts work with new configuration system
- New setup can be completed on fresh machine by copying repo + creating settings.local.yaml
- No hardcoded absolute paths remain in tracked files
- All prompt templates are single-sourced (no duplication)
- Claude Code and Copilot CLI continue to work via integration scripts