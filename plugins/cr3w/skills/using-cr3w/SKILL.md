---
name: using-cr3w
description: Bootstrap CR3W toolkit - establishes available domain skills and when to use them. Load at session start or when working in a CR3W-configured project.
---

# Using CR3W

CR3W (read as "crew") is a domain-specific development toolkit. It provides
skills for building software using internal patterns and frameworks.

It is one plugin in the cr3w marketplace. Project-specific plugins install
separately and bring their own skills and their own `using-*` bootstrap, so
whatever is loaded in this session is what is available - do not assume a
skill from another plugin is present.

## Available Domain Skills

Load these based on your current task:

| Skill | Load When |
|-------|-----------|
| `cqrs-dotnet` | Implementing .NET backend features using CQRS pattern (MediatR, commands, queries) |
| `service-layer-dotnet` | Implementing .NET backend with traditional service layer (not CQRS) |
| `react-ui` | Building React frontend components, pages, or hooks |
| `angular-ui` | Building Angular frontend components, services, or modules |
| `dotnet-testing` | Writing .NET tests (xUnit, NSubstitute, FluentAssertions) |
| `ticket-writer` | Writing tickets (user stories, bugs, tasks) for any tracker - light by default: short why, expected changes, Acceptance Criteria |
| `ticket-writer-detailed` | Writing a detailed, full-section ticket - only when the user explicitly asks for one |
| `ticket-publisher` | Creating a reviewed, drafted ticket in the project's tracker (Jira, Azure DevOps, GitHub, Linear) |
| `workspace-integration` | Understanding multi-repo project structure and config |
| `weekly-status` | Generating manager-facing weekly status reports |

### Ticket Writing Notes

`ticket-writer` is tracker-agnostic. By default it writes a light ticket with
only a short why, the expected changes, and Acceptance Criteria (no Why or What headings) as
plain markdown for any platform, and never invents a project name, project
key, ticket ID, or sprint. Use `ticket-writer-detailed` only when the user asks
for a detailed or full ticket (background, technical notes, notes, out of
scope, complexity). Keep business tickets free of technical vocabulary, and
end every ticket with Acceptance Criteria. Writers save a draft to a scratch
folder (`.cr3w/drafts/`), then run the review themselves (Plannotator when
available, a chat prompt otherwise) and save the ticket into the tickets folder
once approved. Last, `ticket-publisher` finds the tracker and an MCP
server or CLI for it and creates the ticket with each section in the matching
field. When a writer runs as an agent, it returns the draft path and the main
session runs the review; the publisher agent returns a preview and creates the
ticket only after the user confirms in the main session.

## How to Use Skills

Load the relevant skill BEFORE writing any implementation code. The skill
provides patterns, conventions, and reference implementations specific to the
organization's codebase.

All CR3W skills follow the Agent Skills open standard, so every supported tool
loads them the same way - by matching your task to the skill's description, or
on explicit request:

**In Claude Code:** Use the `Skill` tool.
**In Copilot CLI:** Use the `skill` tool, or run `/skills`.
**In Codex:** Run `/skills`, type `$` to mention a skill, or let Codex match it.
**In Cursor:** Skills load automatically when a task matches their description.
**In opencode:** Skills auto-load by description, or invoke via the skill tool.
**In Pi.dev:** Skills auto-attach based on task context, or invoke with `/skill:name`.

## Project Context

If the current project has a `.cr3w/` folder, read it for project-specific guidance:

- `.cr3w/context.md` - Architecture, domain knowledge, team conventions
- `.cr3w/workspace.yaml` - Repository list, tech stack, deployment targets

This context supplements the skills with project-specific details like API
endpoints, database schemas, team members, and deployment configurations.
