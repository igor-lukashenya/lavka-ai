# CR3W

**AI-powered engineering command center** — orchestrates agents, skills, and prompts across multi-repo projects.

## What is this?

CR3W is a personal AI ops toolkit that provides:

- **Pi agents** for feature investigation, architecture design, Jira ticket generation, daily logs, and weekly reporting
- **Workflow chains** that compose agents into multi-step pipelines (investigate → design → tickets, daily standup, end-of-week)
- **Daily/weekly workflow** — automated daily engineering logs, manager status reports, and personal weekly synthesis
- **Project workspace configs** that map project structures, repo relationships, and output destinations
- **Portable settings** — clone to any machine, set your local paths, and everything works
- **Obsidian integration** — agent outputs route to your Knowledge Base vault with proper frontmatter

## Quick Start

### 1. Clone and configure local paths

```bash
git clone <repo-url> cr3w
cd cr3w
cp settings.local.yaml.template settings.local.yaml
# Edit settings.local.yaml with YOUR machine paths
```

See [docs/setup.md](docs/setup.md) for detailed setup instructions.

### 2. Run an agent

```bash
# Investigate a feature
/run investigator "How does sample creation work? Project: nutrient-analysis"

# Design a feature
/run designer "Design bulk import for Galleon. Project: galleon"

# Write a Jira ticket
/run jira-writer "Story: Add retry logic to NIR upload. Project: nutrient-analysis"

# Daily engineering log (standup prep)
/run daily-log "Project: nutrient-analysis, today, scope: me"

# Manager-facing weekly status
/run weekly-status "Project: nutrient-analysis, this week"

# Personal weekly synthesis
/run weekly-synthesis "this week"

# Release notes (tag-to-tag)
/run release-notes "nutrient-analysis, from 1.172.4 to 1.172.5"

# Release notes (latest detected tag)
/run release-notes "nutrient-analysis, latest release"

# Code review checklist for a PR
/run review-checklist "nutrient-analysis, compare main..feature/bulk-import"
```

### 3. Run a workflow chain

```bash
# Morning standup — daily logs for all active projects
/run-chain daily-standup -- all projects, today

# Friday — manager status reports + personal synthesis
/run-chain end-of-week -- all projects, this week

# Full investigation → design → Jira tickets pipeline
/run-chain investigate-and-plan -- Add bulk export to Galleon, project: galleon

# Weekly report pipeline
/run-chain weekly-report -- nutrient-analysis, last week
```

## Structure

```
cr3w/
├── .pi/                          # Pi agent integration
│   ├── settings.json             #   Project-level pi config
│   ├── agents/                   #   Agent definitions
│   │   ├── investigator.md       #     Feature investigation
│   │   ├── designer.md           #     Architecture design
│   │   ├── jira-writer.md        #     Jira ticket generation
│   │   ├── reporter.md           #     Weekly report generation
│   │   ├── daily-log.md          #     Daily engineering logs
│   │   ├── weekly-status.md      #     Manager status reports
│   │   ├── weekly-synthesis.md   #     Personal weekly synthesis
│   │   ├── workspace-resolver.md #     Config resolution helper
│   │   ├── investigate-and-plan.chain.md  # Investigation workflow
│   │   ├── weekly-report.chain.md         # Reporting workflow
│   │   ├── daily-standup.chain.md         # Morning standup workflow
│   │   └── end-of-week.chain.md           # Friday workflow
│   └── skills/                   #   Pi-compatible skills
│       ├── workspace-integration/#     Workspace config resolution
│       └── na-story-writer/      #     NA-specific Jira stories
│
├── configs/                      # Per-project workspace definitions
│   ├── _template/                #   Template for new projects
│   ├── nutrient-analysis/        #   Nutrient Analysis project
│   ├── galleon/                  #   Galleon project
│   ├── brewery-management/       #   Brewery Management project
│   └── ...                       #   (8 project configs total)
│
├── templates/                    # Prompt templates (single source of truth)
│   ├── feature-investigation.md
│   ├── architecture-design.md
│   ├── jira-story.md
│   ├── jira-bug.md
│   ├── weekly-report.md
│   ├── daily-log.md
│   ├── weekly-status.md
│   └── weekly-synthesis.md
│
├── scripts/                      # Automation scripts
│   ├── resolve-config.ps1        #   Settings resolver (merges config layers)
│   ├── validate-setup.ps1        #   Setup validation
│   ├── parse-git-tickets.ps1     #   Git log parser with ticket ID extraction
│   ├── generate-weekly-report.ps1#   Git log → weekly report
│   └── scan-repos.ps1            #   Discover repos under project path
│
├── docs/                         # Documentation
│   ├── setup.md                  #   Setup guide for new machines
│   └── agent-development.md      #   How to create new agents/skills
│
├── settings.yaml                 # Global defaults (tracked)
├── settings.local.yaml.template  # Template for local overrides
├── settings.local.yaml           # Machine-specific paths (gitignored)
└── README.md                     # This file
```

## Agents

| Agent | Command | What it does |
|-------|---------|-------------|
| **investigator** | `/run investigator` | Traces features across repos: UI → API → DB |
| **designer** | `/run designer` | Designs multi-repo architecture with diagrams |
| **jira-writer** | `/run jira-writer` | Generates Jira stories and bugs with acceptance criteria |
| **reporter** | `/run reporter` | Compiles weekly reports from git logs |
| **daily-log** | `/run daily-log` | Generates per-project daily engineering logs from git activity |
| **weekly-status** | `/run weekly-status` | Generates manager-facing weekly status per project (polished prose) |
| **weekly-synthesis** | `/run weekly-synthesis` | Compiles daily logs into personal cross-project weekly summary |
| **release-notes** | `/run release-notes` | Generates polished release notes from git tags or date ranges |
| **review-checklist** | `/run review-checklist` | Generates diff-aware PR review checklist based on project patterns |
| **dependency-check** | `/run dependency-check` | Audits packages for vulnerabilities, outdated versions, version mismatches |
| **readiness-report** | `/run readiness-report` | Aggregates pre-release validation into Go/No-Go readiness report |
| **workspace-resolver** | `/run workspace-resolver` | Resolves project config and validates paths |

## Workflow Chains

| Chain | Command | Pipeline |
|-------|---------|----------|
| **investigate-and-plan** | `/run-chain investigate-and-plan` | workspace-resolver → investigator → designer → jira-writer |
| **weekly-report** | `/run-chain weekly-report` | workspace-resolver → reporter |
| **daily-standup** | `/run-chain daily-standup` | workspace-resolver → daily-log |
| **end-of-week** | `/run-chain end-of-week` | workspace-resolver → weekly-status → weekly-synthesis |
| **pre-release** | `/run-chain pre-release` | workspace-resolver → review-checklist → dependency-check → release-notes → readiness-report |

## Daily & Weekly Workflow

CR3W automates your daily standup prep and weekly reporting:

### Morning Standup (daily)

```bash
# Generate daily logs for all projects with git activity
/run-chain daily-standup -- all projects, today

# Or for a single project
/run daily-log "Project: nutrient-analysis, today, scope: me"

# Team view (all authors, not just you)
/run daily-log "Project: nutrient-analysis, today, scope: team"
```

Daily logs are saved to: `3 Projects/{project}/Daily Notes/{YYYY-MM-DD}.md`

Each log includes git activity, ticket references as `[[wikilinks]]`, and a Manual Notes section for you to add decisions, blockers, and context.

### Friday End-of-Week

```bash
# Generate everything: manager status reports + personal synthesis
/run-chain end-of-week -- all projects, this week

# Or generate just the manager status for one project
/run weekly-status "Project: nutrient-analysis, this week"

# Or just your personal weekly synthesis
/run weekly-synthesis "this week"
```

**Weekly status** (for your manager) is saved to: `3 Projects/{project}/Weekly Status/{PREFIX} Weekly Report {date}.md`
- Matches your existing report format: polished prose with bold feature names
- Groups commits by feature, not by individual ticket
- Covers the whole team, not just your commits

**Weekly synthesis** (for you) is saved to: `3 Projects/{project}/Weekly Notes/{week}.md`
- Cross-project summary with `[[wikilinks]]` to projects and tickets
- Aggregates decisions and blockers from your daily Manual Notes

### Obsidian Output Structure

```
Knowledge Base/
├── 2 Daily/                                    ← UNTOUCHED (your personal daily notes)
├── 3 Projects/
│   ├── Nutrient Analysis/
│   │   ├── Daily Notes/2026-04-29.md           ← daily-log agent
│   │   ├── Weekly Status/NA Weekly Report ...   ← weekly-status agent
│   │   └── Weekly Notes/2026-W18.md            ← weekly-synthesis agent
│   ├── Galleon/
│   │   ├── Daily Notes/...
│   │   └── Weekly Status/GAL Weekly Report ...
│   └── ...
```

### Task Management Integration

Each project's `workspace.yaml` defines its task management tool for ticket ID parsing:

```yaml
task_management:
  tool: "jira"              # jira | azure-devops | github | none
  project_key: "COR"        # Ticket ID pattern (e.g., COR-\d+)
  status_prefix: "NA"       # Prefix for weekly status filenames
```

Phase 1 (current): Ticket IDs are parsed from git commit messages.
Phase 2 (future): Direct API integration with Jira/Azure DevOps for status enrichment.

## Release Notes

Generate polished release notes from git history across all repos in a project:

```bash
# Tag-to-tag (most precise)
/run release-notes "nutrient-analysis, from 1.172.4 to 1.172.5"

# Date range
/run release-notes "nutrient-analysis, from 2026-04-14 to 2026-04-28"

# Latest release (auto-detects latest tag)
/run release-notes "nutrient-analysis, latest release"

# With additional context
/run release-notes "nutrient-analysis, from 1.172.4 to 1.172.5.
  Note: The bulk import was requested by QA. LIFT integration is Phase 1 only."
```

Release notes are saved to: `3 Projects/{project}/Releases/{version}.md`

The agent:
- Scans ALL repos in the project (API, UI, services)
- Groups commits by feature, not by individual ticket
- Categorizes into Features, Bug Fixes, Improvements
- Writes polished prose matching your existing report style
- Includes frontmatter with version, date, and repo tags for Obsidian search

## Code Review

Generate a diff-aware review checklist before or during PR reviews:

```bash
# Compare branches
/run review-checklist "nutrient-analysis, compare main..feature/bulk-import"

# Last N commits
/run review-checklist "brewery-management, last 10 commits"

# Specific repo
/run review-checklist "nutrient-analysis, repo: Nutrient-Analysis-API, branch: feature/bulk-import"
```

The agent:
- Analyzes `git diff --name-only` to detect changed file types
- Reads project `context.md` for tech stack patterns (CQRS, shared libs, etc.)
- Generates **max 15-20 targeted checks** to avoid review fatigue
- Prioritizes: 🔴 Critical (security, auth) → 🟡 Architecture (patterns) → 🟢 Quality (tests)
- Skips categories with no changes

## Pre-Release Validation

Run the full pre-release workflow with one command:

```bash
/run-chain pre-release -- nutrient-analysis, from 1.172.4 to 1.172.5
```

This runs 5 steps automatically:
1. **workspace-resolver** — resolves project config and repos
2. **review-checklist** — diff-aware code review of the release changes
3. **dependency-check** — audits for vulnerable/outdated packages
4. **release-notes** — generates polished release notes
5. **readiness-report** — aggregates everything into Go/No-Go report

Produces 2 files in `3 Projects/{project}/Releases/`:
- `{version}.md` — release notes
- `{version}-readiness.md` — readiness report with ✅ GO / ⚠️ CONDITIONAL / ❌ NO-GO status

## Settings System

CR3W uses a layered configuration system for portability:

| File | Tracked? | Purpose |
|------|----------|---------|
| `settings.yaml` | Yes | Global defaults, schema, documentation |
| `settings.local.yaml` | No (gitignored) | Machine-specific paths |
| `settings.local.yaml.template` | Yes | Copy-and-fill template |

```bash
# View resolved config
powershell -File scripts/resolve-config.ps1 -Format flat

# View config for a project
powershell -File scripts/resolve-config.ps1 -Project nutrient-analysis -Format flat

# Get a single value
powershell -File scripts/resolve-config.ps1 -Property "paths.obsidian_vault"
```

## Adding a New Project

1. Copy template: `cp -r configs/_template configs/{project-name}`
2. Edit `configs/{project-name}/workspace.yaml` with repos, projects, destinations
3. Edit `configs/{project-name}/context.md` with tech stack and background
4. Add to `settings.yaml` (tracked): add project key under `paths.projects`
5. Add to `settings.local.yaml` (local): set the actual path on your machine
6. Validate: `powershell -File scripts/validate-setup.ps1`

See [docs/setup.md](docs/setup.md) for detailed instructions.

## Adding New Agents and Skills

See [docs/agent-development.md](docs/agent-development.md) for how to create new agents, skills, chains, and project-specific skills.

## Compatibility

CR3W also works with other AI tools via integration guides:

- **Claude Code**: See `claude-code/README.md`
- **GitHub Copilot CLI**: See `copilot-cli/README.md`

These tools can reference workspace configs and templates directly.
