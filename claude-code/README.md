# Archon — Claude Code Configuration

# When using Claude Code from a customer workspace, provide this context:
# 1. Point Claude to the archon workspace config
# 2. Use CLAUDE.md at the customer workspace root for per-customer instructions

# Global instructions for Claude Code sessions
# Place this as CLAUDE.md in the directory where you run Claude Code

## How to use

### From a customer workspace (e.g., C:\Cargill):
# Create C:\Cargill\CLAUDE.md with content like:

```markdown
# Cargill Workspace — Claude Code Instructions

## Workspace Structure
This directory contains all repositories for the Cargill customer.
See `C:\My Projects\archon\configs\cargill\workspace.yaml` for full project structure.
See `C:\My Projects\archon\configs\cargill\context.md` for customer context.

## Key Rules
- All APIs use CQRS pattern (CDS-CQRS library)
- All UIs share components from CDS-UI-Library — check there before creating new ones
- Infrastructure is Bicep-based (CDS-FD-APIM-Premium, CDS-Shared-FrontDoor-Premium)
- Follow existing patterns in each repo — don't introduce new frameworks

## Available Skills (from Archon)
When I ask you to:
- "investigate feature X" → follow archon/skills/investigate-feature/
- "design feature X" → follow archon/skills/design-feature/
- "write jira ticket for X" → follow archon/skills/write-jira-ticket/
- "generate weekly report" → follow archon/skills/weekly-report/

Read the skill README for instructions and output format.

## Output Destinations
Architecture docs → Obsidian vault (see workspace.yaml destinations)
Jira tickets → Obsidian vault drafts folder for review
Weekly reports → Obsidian vault weekly reports folder
```

### From the archon directory itself:
# Claude Code will see all configs, skills, and prompts directly.
