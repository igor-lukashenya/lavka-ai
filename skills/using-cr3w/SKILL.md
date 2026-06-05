---
name: using-cr3w
description: Bootstrap CR3W toolkit - establishes available domain skills and when to use them. Load at session start or when working in a CR3W-configured project.
---

# Using CR3W

CR3W (read as "crew") is a domain-specific development toolkit. It provides
skills for building software using internal patterns and frameworks.

## Available Domain Skills

Load these based on your current task:

| Skill | Load When |
|-------|-----------|
| `cqrs-dotnet` | Implementing .NET backend features using CQRS pattern (MediatR, commands, queries) |
| `service-layer-dotnet` | Implementing .NET backend with traditional service layer (not CQRS) |
| `react-ui` | Building React frontend components, pages, or hooks |
| `angular-ui` | Building Angular frontend components, services, or modules |
| `dotnet-testing` | Writing .NET tests (xUnit, NSubstitute, FluentAssertions) |
| `ticket-writer` | Creating work item tickets (user stories, bugs, tasks) |
| `workspace-integration` | Understanding multi-repo project structure and config |
| `na-search-index` | Working with Nutrient Analysis search index (domain-specific) |

## How to Use Skills

Load the relevant skill BEFORE writing any implementation code. The skill
provides patterns, conventions, and reference implementations specific to the
organization's codebase.

**In Copilot CLI:** Use the `skill` tool to load a skill by name.
**In Claude Code:** Use the `Skill` tool.
**In Pi.dev:** Skills auto-attach based on task context, or invoke with `/skill:name`.
**In Codex:** Use the `skill` tool.

## Project Context

If the current project has a `.cr3w/` folder, read it for project-specific guidance:

- `.cr3w/context.md` - Architecture, domain knowledge, team conventions
- `.cr3w/workspace.yaml` - Repository list, tech stack, deployment targets

This context supplements the skills with project-specific details like API
endpoints, database schemas, team members, and deployment configurations.

## Agents

CR3W includes specialized agents for automated workflows:

| Agent | Purpose |
|-------|---------|
| `reporter` | Generate weekly engineering reports from git activity |
| `weekly-status` | Manager-facing weekly status reports |
| `scout` | Explore codebase across multiple repos |
| `designer` | Design features with architecture considerations |
| `api-worker` | Implement backend API features |
| `ui-worker` | Implement frontend UI features |
| `bug-investigator` | Trace and diagnose bugs |
| `ticket-writer` | Write structured work items |

**In Copilot CLI:** Agents are available at `~/.copilot/agents/` if installed via
`npx @cr3w/toolkit install-agents --target copilot`.
**In Pi.dev:** Agents are auto-discovered from the package.

## Workflows (Chains)

Multi-step workflows that orchestrate agents in sequence:

- `feature-implementation` - Scout, plan, implement (API + UI), test
- `bug-fix` - Investigate, root cause, fix, regression test
- `investigate-and-plan` - Scout, save findings, design, create tickets
- `weekly-report` - Scan git, summarize, format report

Read workflow files from `chains/` for step-by-step orchestration details.
