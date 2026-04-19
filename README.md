# 🏛️ Archon

**AI-powered engineering command center** — orchestrates agents, skills, and prompts across multi-repo customer projects.

## What is this?

Archon is a personal AI ops toolkit that provides:

- **Reusable skills & prompts** for LLM agents (Copilot CLI, Claude Code, etc.)
- **Customer workspace configs** that map project structures, repo relationships, and output destinations
- **Automation scripts** for cross-repo investigations, architecture design, Jira ticket generation, and weekly reporting
- **Flexible destination routing** — outputs go to Obsidian, Jira, or wherever you configure

## Structure

```
archon/
├── configs/                 # Per-customer workspace definitions
│   ├── _template/           # Template for onboarding new customers
│   └── cargill/             # Example: Cargill customer config
│
├── skills/                  # Reusable agent skills
│   ├── investigate-feature/ # Explore existing features across repos
│   ├── design-feature/      # Create architecture for cross-repo features
│   ├── write-jira-ticket/   # Generate Jira tickets from specs
│   └── weekly-report/       # Compile weekly reports for Obsidian
│
├── prompts/                 # Reusable prompt templates
│   ├── feature-investigation.md
│   ├── architecture-design.md
│   ├── jira-story-template.md
│   ├── jira-bug-template.md
│   └── weekly-report-template.md
│
├── scripts/                 # Automation scripts (PowerShell, etc.)
├── claude-code/             # Claude Code specific configs
└── copilot-cli/             # Copilot CLI specific configs
```

## Quick Start

### 1. Configure a customer workspace

Copy the template and edit for your customer:

```bash
cp -r configs/_template configs/my-customer
# Edit configs/my-customer/workspace.yaml
```

### 2. Run from the customer workspace root

```bash
cd C:\MyCustomer
# Start Copilot CLI or Claude Code — they read archon configs for context
```

### 3. Use skills and prompts

Skills and prompts reference `workspace.yaml` to understand project structure, repo locations, and where to route outputs.

## Adding a New Customer

1. Copy `configs/_template/` → `configs/{customer-name}/`
2. Edit `workspace.yaml` with their repos, projects, and destinations
3. Edit `context.md` with high-level customer background
4. Create the corresponding folder in your Obsidian vault

## Philosophy

- **Customer-agnostic**: Archon lives outside any customer directory
- **Config-driven**: All paths, destinations, and mappings in YAML
- **Agent-friendly**: Structured so LLMs can parse and act on configs
- **Reusable**: Same skills/prompts work across any customer
