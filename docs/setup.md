# Setup Guide

How to set up CR3W on a new machine.

## Prerequisites

- **Git** — for cloning and repo scanning
- **PowerShell** — for scripts (Windows built-in, or PowerShell Core on Mac/Linux)
- **Pi** — the coding agent (`npm install -g @mariozechner/pi-coding-agent`)
- **A provider** — e.g. GitHub Copilot, Anthropic, OpenAI (see pi docs for `/login`)

## Step 1: Clone the Repository

```bash
git clone <cr3w-repo-url> "C:\My Projects\cr3w"
cd "C:\My Projects\cr3w"
```

The path doesn't matter — CR3W detects its own root automatically.

## Step 2: Create Local Settings

```bash
cp settings.local.yaml.template settings.local.yaml
```

Edit `settings.local.yaml` with your machine-specific paths:

```yaml
paths:
  obsidian_vault: "C:\\Users\\YourName\\Documents\\Knowledge Base"

  projects:
    nutrient-analysis: "C:\\Cargill"
    galleon: "C:\\Cargill"
    cds-shared: "C:\\Cargill"
    unity: "C:\\Cargill"
    dairy-enteligen: "C:\\Cargill"
    na-integrations: "C:\\Cargill"
    brewery-management: "C:\\Armada"
    armada-shared: "C:\\Armada"

git:
  author: "YourName"
```

**This file is gitignored** — it never gets committed.

## Step 3: Clone Project Repos

For each project, clone repos into the base path you configured:

```bash
mkdir C:\Cargill
cd C:\Cargill
git clone <nutrient-analysis-api-url> Nutrient-Analysis-API
git clone <nutrient-analysis-ui-url> Nutrient-Analysis-UI
# ... etc, matching the names in configs/nutrient-analysis/workspace.yaml
```

Repo folder names must match the `path` field in the project's `workspace.yaml`.

## Step 4: Validate Setup

```bash
cd "C:\My Projects\cr3w"
powershell -ExecutionPolicy Bypass -File scripts/validate-setup.ps1
```

This checks:
- settings.local.yaml exists and has values
- All project base paths exist
- Obsidian vault path exists
- Repos listed in workspace.yaml exist on disk
- Pi agents, chains, skills are discoverable

## Step 5: Verify Pi Integration

Start pi in the cr3w directory:

```bash
cd "C:\My Projects\cr3w"
pi
```

Then verify agents are loaded:

```bash
/agents
```

You should see 8 agents (investigator, designer, jira-writer, reporter, daily-log, weekly-status, weekly-synthesis, workspace-resolver) and 4 chains (investigate-and-plan, weekly-report, daily-standup, end-of-week).

## Step 6: Test

```bash
# Test workspace resolution
/run workspace-resolver "Resolve workspace for nutrient-analysis"

# Test daily log generation
/run daily-log "Project: nutrient-analysis, today, scope: me"
```

## Task Management Configuration

Each project has a `task_management` section in its `workspace.yaml` that defines how ticket IDs are parsed from git commits:

```yaml
task_management:
  tool: "jira"              # jira | azure-devops | github | none
  project_key: "COR"        # Regex prefix for ticket IDs (e.g., COR-\d+)
  status_prefix: "NA"       # Prefix for weekly status filenames
  base_url: "https://company.atlassian.net"
```

| Field | Purpose |
|-------|---------|
| `tool` | Which task management system (for future API integration) |
| `project_key` | Ticket ID prefix used in git commit messages |
| `status_prefix` | Short prefix for weekly status report filenames |
| `base_url` | URL of the task management instance (for future API use) |

**Important**: `project_key` must match what your team actually uses in commit messages. Check with `git log --oneline` in a repo to see the pattern (e.g., `COR-20988: fix validation` → project_key is `COR`).

## Daily & Weekly Workflow Setup

The daily/weekly workflow uses Obsidian for output. Each project's `workspace.yaml` defines where files go via `destinations.obsidian.base`.

Output locations:
- **Daily logs**: `{vault}/3 Projects/{project}/Daily Notes/{date}.md`
- **Weekly status** (manager): `{vault}/3 Projects/{project}/Weekly Status/{PREFIX} Weekly Report {date}.md`
- **Weekly synthesis** (personal): `{vault}/3 Projects/{project}/Weekly Notes/{week}.md`

Make sure the following folders exist in your Obsidian vault for each project:
- `Daily Notes/`
- `Weekly Status/`
- `Weekly Notes/`

These are created automatically when the agents write their first output.

### Usage

```bash
# Morning: generate daily logs for standup prep
/run-chain daily-standup -- all projects, today

# Friday: generate manager status + personal synthesis
/run-chain end-of-week -- all projects, this week

# Single project daily log
/run daily-log "Project: nutrient-analysis, today, scope: me"

# Single project manager status
/run weekly-status "Project: nutrient-analysis, this week"
```

## Release Notes

The `release-notes` agent generates polished release notes from git history.

Output location: `{vault}/3 Projects/{project}/Releases/{version}.md`

Make sure `Releases/` folder exists in each project's Obsidian folder (created automatically on first run).

### Scoping methods

| Method | Example |
|--------|--------|
| Tag-to-tag | `/run release-notes "nutrient-analysis, from 1.172.4 to 1.172.5"` |
| Date range | `/run release-notes "nutrient-analysis, from 2026-04-14 to 2026-04-28"` |
| Latest tag | `/run release-notes "nutrient-analysis, latest release"` |

You can add extra context inline:
```bash
/run release-notes "nutrient-analysis, from 1.172.4 to 1.172.5.
  Note: Bulk import was requested by QA team. LIFT integration is Phase 1."
```

The agent scans all repos in the project, groups by feature, and produces prose matching your existing report style.

### Tag detection

To see available tags for a repo:
```bash
powershell -File scripts/get-git-tags.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API" -Count 5
```

## Code Review Checklist

The `review-checklist` agent generates a diff-aware PR review checklist.

```bash
# Before reviewing a PR
/run review-checklist "nutrient-analysis, compare main..feature/bulk-import"

# Quick review of recent changes
/run review-checklist "nutrient-analysis, last 5 commits"
```

The agent reads your project's `context.md` to tailor checks to your tech stack:
- Cargill projects: CDS-CQRS compliance, CDS-UI-Library usage, Azure patterns
- Armada projects: MediatR patterns, React hooks, PostgreSQL, Docker

Max 15-20 items per checklist, prioritized: 🔴 Critical → 🟡 Architecture → 🟢 Quality.

## Pre-Release Validation

The `pre-release` chain runs the full release preparation workflow:

```bash
/run-chain pre-release -- nutrient-analysis, from 1.172.4 to 1.172.5
```

This runs: review-checklist → dependency-check → release-notes → readiness-report

The readiness report is saved to `{vault}/3 Projects/{project}/Releases/{version}-readiness.md` with a clear Go/No-Go status.

You can also run individual steps:
```bash
/run dependency-check "Project: nutrient-analysis"
/run readiness-report "nutrient-analysis, version 1.172.5"
```

## Troubleshooting

### "No settings.local.yaml found"

Copy the template:
```bash
cp settings.local.yaml.template settings.local.yaml
```

### "Project path does not exist"

The path in `settings.local.yaml` doesn't exist. Either:
- Create the directory and clone the repos
- Update the path in `settings.local.yaml`

### "Obsidian vault path does not exist"

Update `paths.obsidian_vault` in `settings.local.yaml` to your actual vault location.

### Agent model errors ("model not supported")

Your provider may not support the model. Edit `.pi/settings.json`:

```json
{
  "subagents": {
    "agentOverrides": {
      "daily-log": { "model": "your-provider/your-model" }
    }
  }
}
```

### Agents not showing up

Make sure you're running pi from the cr3w directory. Pi discovers `.pi/agents/` relative to `cwd`.

### Wrong ticket IDs parsed

Check `task_management.project_key` in the project's `workspace.yaml`. Run the parser manually to test:
```bash
powershell -File scripts/parse-git-tickets.ps1 -RepoPath "C:\path\to\repo" -StartDate "2026-04-21" -EndDate "2026-04-28" -TicketPattern "COR-\d+"
```

## Adding a New Machine

1. `git clone` the repo
2. `cp settings.local.yaml.template settings.local.yaml`
3. Edit paths for the new machine
4. Clone project repos to the configured paths
5. Run `scripts/validate-setup.ps1` to verify

That's it — everything else is tracked in git.
