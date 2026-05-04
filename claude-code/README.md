# CR3W — Claude Code Integration

## Automatic Setup

Generate a `CLAUDE.md` context file for any project workspace:

```bash
# Generate for Cargill (writes to C:\Cargill\CLAUDE.md)
powershell -ExecutionPolicy Bypass -File scripts\claude-code-context.ps1 -Project nutrient-analysis

# Preview without writing
powershell -ExecutionPolicy Bypass -File scripts\claude-code-context.ps1 -Project nutrient-analysis -DryRun

# Custom output path
powershell -ExecutionPolicy Bypass -File scripts\claude-code-context.ps1 -Project nutrient-analysis -OutputPath "C:\Cargill\CLAUDE.md"
```

The generated `CLAUDE.md` includes:
- Workspace config paths and resolution commands
- Tech stack and key rules from project context
- Available Pi agents and workflow chains
- Template references for structured output
- Obsidian vault output destinations

## Manual Setup

If you prefer to write your own `CLAUDE.md`, include these key references:

```markdown
## Workspace
- Config: {cr3w_path}\configs\{customer}\workspace.yaml
- Context: {cr3w_path}\configs\{customer}\context.md

## Resolve Config
powershell -ExecutionPolicy Bypass -File "{cr3w_path}\scripts\resolve-config.ps1" -Project {project} -Format json

## Templates
- Feature investigation: {cr3w_path}\templates\feature-investigation.md
- Architecture design: {cr3w_path}\templates\architecture-design.md
- Jira story: {cr3w_path}\templates\jira-story.md
- Jira bug: {cr3w_path}\templates\jira-bug.md
- Weekly report: {cr3w_path}\templates\weekly-report.md
```

## From the CR3W Directory

When running Claude Code from the cr3w directory itself, it has direct access
to all configs, templates, agents, and skills.
