# CR3W Toolkit

Domain-specific development toolkit: CQRS, React, Angular, .NET testing
patterns and project workflows.

Part of the [cr3w marketplace](https://github.com/igor-lukashenya/cr3w).

## Skills

| Skill | Load When |
|-------|-----------|
| `using-cr3w` | Bootstrap - lists the skills in this plugin |
| `cqrs-dotnet` | Implementing .NET backend features using CQRS (MediatR, commands, queries) |
| `service-layer-dotnet` | Implementing .NET backend with a traditional service layer |
| `react-ui` | Building React components, pages, or hooks |
| `angular-ui` | Building Angular components, services, or modules |
| `dotnet-testing` | Writing .NET tests (xUnit, NSubstitute, FluentAssertions) |
| `ticket-writer` | Writing light tickets (stories, bugs, tasks) for any tracker: short why, expected changes, Acceptance Criteria; runs the review (Plannotator when available) and saves the approved ticket |
| `ticket-writer-detailed` | Writing detailed, full-section tickets when explicitly requested |
| `ticket-publisher` | Creating a reviewed ticket in Jira, Azure DevOps, GitHub Issues, or Linear via MCP or CLI |
| `workspace-integration` | Understanding multi-repo project structure and config |
| `weekly-status` | Generating manager-facing weekly status reports |

## Agents

| Agent | Delegates to | Tier |
|-------|--------------|------|
| `cr3w-weekly-status` | `weekly-status` skill | `balanced` |
| `cr3w-ticket-writer` | `ticket-writer` skill | `balanced` |
| `cr3w-ticket-writer-detailed` | `ticket-writer-detailed` skill | `frontier` |
| `cr3w-ticket-publisher` | `ticket-publisher` skill | `cheap` |

## Install

```text
/plugin marketplace add igor-lukashenya/cr3w
/plugin install cr3w@cr3w
```

Run `make list PLUGIN=cr3w` in the marketplace repo for install commands for
every supported tool.
