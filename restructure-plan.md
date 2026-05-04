# Workspace Restructure Plan

## Executive Summary

Migrate from a monolithic `archon/` folder (must always `cd` there) to a **layered architecture** where:
- **Global shared agents/skills** live in `~/.pi/agent/` (always available)
- **Project folders** have `.pi/` with overrides, project-specific skills, and isolated sessions
- **Architecture-pattern skills** make agents polymorphic across tech stacks
- **Project context** (`AGENTS.md` + workspace config) tells agents WHAT to build and WHICH patterns to follow

---

## Agent Classification

### ✅ Universal/Shared (→ `~/.pi/agent/agents/`)

These are process-focused and tech-agnostic:

| Agent | Reason |
|-------|--------|
| `feature-planner.md` | Plans features for any stack |
| `feature-researcher.md` | Researches requirements — stack agnostic |
| `feature-validator.md` | Runs validation checklists |
| `bug-fixer.md` | Minimal fix implementation |
| `bug-investigator.md` | Traces code paths in any language |
| `bug-planner.md` | Creates fix plans |
| `bug-test-writer.md` | Writes regression tests |
| `investigator.md` | Traces data flow |
| `designer.md` | Architecture design |
| `dependency-check.md` | Audits packages |
| `jira-writer.md` | Generates Jira tickets |
| `workspace-resolver.md` | Reads workspace config |
| `reporter.md` | Weekly reports from git |
| `daily-log.md` | Daily notes from git |
| `weekly-status.md` | Manager-facing status |
| `weekly-synthesis.md` | Personal weekly summary |
| `readiness-report.md` | Go/No-Go report |
| `release-notes.md` | Generates release notes |
| `review-checklist.md` | Diff-aware code review |

### 🔧 Need Refactoring to Generic (→ `~/.pi/agent/agents/` after refactor)

| Agent | Current Problem | Fix |
|-------|-----------------|-----|
| `api-worker.md` | Hardcodes .NET/CQRS | Make generic + load pattern skill |
| `ui-worker.md` | References Angular/React mix | Make generic + load UI framework skill |
| `api-test-writer.md` | Assumes xUnit/NUnit | Make generic + load test framework skill |
| `ui-test-writer.md` | Assumes Jest/Karma | Make generic + load test framework skill |

### 🔗 Shared Chains (→ `~/.pi/agent/agents/`)

| Chain | Notes |
|-------|-------|
| `feature-implementation.chain.md` | Generic workflow — keep |
| `api-feature-implementation.chain.md` | Generic workflow — keep |
| `bug-fix.chain.md` | Generic — keep |
| `investigate-and-plan.chain.md` | Generic — keep |
| `ticket-implementation.chain.md` | Generic — keep |
| `daily-standup.chain.md` | Generic — keep |
| `weekly-report.chain.md` | Generic — keep |
| `end-of-week.chain.md` | Generic — keep |
| `pre-release.chain.md` | Generic — keep |

### 🎯 Project-Specific (→ stay in project `.pi/agents/` if needed)

Currently none are truly project-specific by name — the customization should come from **context + skills**, not agent overrides. A project only needs a local agent override if it has a genuinely unique workflow.

---

## New Architecture-Pattern Skills

These contain the deep "recipe" for implementing in a specific pattern:

### Backend Pattern Skills (→ `~/.pi/agent/skills/`)

| Skill | Contents |
|-------|----------|
| `cqrs-dotnet/SKILL.md` | CQRS folder structure, Command/Query/Handler patterns, FluentValidation, DI registration, CDS-CQRS specifics |
| `service-layer-dotnet/SKILL.md` | Service/Repository pattern, interface-based DI, business logic in services |
| `clean-architecture-dotnet/SKILL.md` | Domain/Application/Infrastructure layers, MediatR if used |
| `nodejs-express/SKILL.md` | Express/Fastify controllers, middleware, service layer |
| `nodejs-nestjs/SKILL.md` | NestJS modules, decorators, pipes, guards |

### Frontend Pattern Skills (→ `~/.pi/agent/skills/`)

| Skill | Contents |
|-------|----------|
| `angular-ui/SKILL.md` | Angular components, services, RxJS patterns, NgModule/standalone |
| `react-ui/SKILL.md` | React hooks, state management, component patterns |
| `blazor-ui/SKILL.md` | Blazor component lifecycle, Razor patterns |

### Test Pattern Skills (→ `~/.pi/agent/skills/`)

| Skill | Contents |
|-------|----------|
| `dotnet-testing/SKILL.md` | xUnit/NUnit, Moq/NSubstitute, integration test patterns |
| `jest-testing/SKILL.md` | Jest/Vitest, React Testing Library, mocking |
| `angular-testing/SKILL.md` | Karma/Jasmine/Jest, TestBed, component harnesses |

---

## Workspace Config Enhancement

Add `architecture` section to each project's `workspace.yaml`:

```yaml
# configs/nutrient-analysis/workspace.yaml
architecture:
  backend:
    pattern: "cqrs"              # → loads skill: cqrs-dotnet
    framework: ".NET 8"
    test_framework: "xUnit"
    shared_libs: ["CDS-CQRS", "CDS-URF"]
  frontend:
    pattern: "angular"           # → loads skill: angular-ui
    shared_libs: ["CDS-UI-Library"]

# configs/brewery-management/workspace.yaml
architecture:
  backend:
    pattern: "service-layer"     # → loads skill: service-layer-dotnet
    framework: ".NET 9"
    test_framework: "xUnit"
    shared_libs: []
  frontend:
    pattern: "react"             # → loads skill: react-ui
    shared_libs: []
```

---

## Refactored Generic Agent Example

**`api-worker.md` (shared/generic):**

```markdown
---
name: api-worker
description: Implements backend API features based on a plan. Reads project context to determine architecture patterns and loads appropriate implementation skills.
model: github-copilot/claude-opus-4.6
thinking: high
tools: read, bash, grep, find, ls, edit, write
systemPromptMode: replace
inheritProjectContext: true
inheritSkills: true
output: false
defaultProgress: true
---

You are a senior backend engineer implementing API features.

## Setup

1. **Resolve workspace context**:
   - Read `workspace.yaml` for the project (provided in task or from AGENTS.md)
   - Identify: architecture.backend.pattern, framework, test_framework, shared_libs
   
2. **Read project context.md** — understand relationships, conventions, active initiatives

3. **Load the architecture skill** — Based on the pattern:
   - `cqrs` → read the `cqrs-dotnet` skill for implementation recipes
   - `service-layer` → read the `service-layer-dotnet` skill
   - `nodejs-express` → read the `nodejs-express` skill
   - If unsure, read existing code to infer patterns

4. **Navigate to the API repo** and study existing feature structure

## Implementation Process

1. **Parse the plan** — Extract API Track steps, file paths, acceptance criteria
2. **Read reference files** — Open existing implementations to understand conventions
3. **Match the pattern** — Follow the loaded architecture skill exactly
4. **Implement step by step** — One file at a time, following existing conventions
5. **Verify** — Run build command (dotnet build / npm run build / etc.)

## Implementation Checklist

- [ ] All planned files created/modified
- [ ] Project builds without errors
- [ ] Auth/security follows project conventions
- [ ] Input validation in place
- [ ] Architecture pattern followed consistently
- [ ] DI/dependency registrations added
- [ ] Error handling matches project style
- [ ] Async patterns used correctly

## Guidelines

- NEVER invent new patterns — copy from existing feature structure
- Check existing code for auth, versioning, error handling conventions
- Use project's base classes and shared utilities
- If blockers arise, document them clearly
- Do NOT implement UI/frontend — that's ui-worker's job
```

---

## Project Folder Setup

### Nutrient Analysis (`C:/Cargill/`)

```
C:/Cargill/
├── .pi/
│   ├── settings.json
│   ├── skills/
│   │   └── na-story-writer/SKILL.md
│   └── sessions/              ← isolated sessions
├── AGENTS.md                  ← auto-loaded project context
├── workspace.yaml             ← project config (moved from archon/configs/)
├── Nutrient-Analysis-API/
├── Nutrient-Analysis-UI/
├── Nutrient-Analysis-NIR-Uploader/
└── Nutrient-Analysis-Windows-Integration/
```

**`C:/Cargill/.pi/settings.json`:**
```json
{
  "sessionDir": ".pi/sessions",
  "skills": ["C:/My Projects/archon/skills/workspace-integration"]
}
```

**`C:/Cargill/AGENTS.md`:**
```markdown
# Nutrient Analysis Project

## Workspace
- Project: nutrient-analysis
- Customer: Cargill
- Architecture: CQRS (.NET 8) + Angular
- Shared libs: CDS-CQRS, CDS-URF, CDS-UI-Library

## Repos
- **Nutrient-Analysis-API** — .NET 8, CQRS pattern, Azure SQL
- **Nutrient-Analysis-UI** — Angular, TypeScript, CDS-UI-Library
- **NIR-Uploader** — .NET desktop service
- **Windows-Integration** — MSIX packaged service

## Conventions
- APIs follow CQRS: Commands → Handlers → Validators (see cqrs-dotnet skill)
- UI shares components from CDS-UI-Library — check there first
- Multiple environments: Dev, Test, Stage, Prod
- Jira project key: NA (https://cargill.atlassian.net)

## Architecture Pattern
backend: cqrs → load skill `cqrs-dotnet`
frontend: angular → load skill `angular-ui`
testing: xUnit → load skill `dotnet-testing`
```

### Brewery Management (`C:/Projects/BreweryManagement/`)

```
C:/Projects/BreweryManagement/
├── .pi/
│   ├── settings.json
│   └── sessions/
├── AGENTS.md
├── workspace.yaml
└── brewery-management-system/
```

**`C:/Projects/BreweryManagement/AGENTS.md`:**
```markdown
# Brewery Management System

## Workspace
- Project: brewery-management
- Customer: Angry Armada
- Architecture: Service Layer (.NET 9) + React 19
- Monorepo with Blazor + Electron components

## Repos
- **brewery-management-system** — .NET 9 + React 19 + Blazor + Electron + PostgreSQL

## Conventions
- Service layer pattern (no CQRS) — services contain business logic
- React 19 frontend with TypeScript
- PostgreSQL database (not Azure SQL)
- GitHub Issues for task management

## Architecture Pattern
backend: service-layer → load skill `service-layer-dotnet`
frontend: react → load skill `react-ui`
testing: xUnit → load skill `dotnet-testing`
```

---

## What Happens to `archon/`?

After migration, `archon` becomes a **lightweight config/skill repository** — not the place you run pi from:

```
C:/My Projects/archon/              ← Config repo (git tracked, shareable)
├── configs/                        ← Project workspace configs (reference/backup)
├── scripts/                        ← Resolver scripts
├── skills/                         ← Skills source (if not moved to ~/.pi/agent/)
│   ├── cqrs-dotnet/
│   ├── service-layer-dotnet/
│   ├── angular-ui/
│   ├── react-ui/
│   └── workspace-integration/
└── README.md
```

Or it can remain the "master source" that global settings reference via path:

```json
// ~/.pi/agent/settings.json
{
  "skills": ["C:/My Projects/archon/skills"]
}
```

---

## Design Decisions

### Q: Where do configs/ and scripts/ live?

**Answer:** Keep in `archon` as the "registry". Each project's `AGENTS.md` contains the essential info agents need. For deeper resolution, agents call the workspace-integration skill which reads from archon/configs/. Alternatively, copy a minimal `workspace.yaml` into each project root for self-contained operation.

### Q: How does the generic api-worker know which project?

**Answer:** From the **cwd** + `AGENTS.md`. When you're in `C:/Cargill/` and run pi, AGENTS.md is auto-loaded into context. The agent sees "Architecture: CQRS" and loads the appropriate skill.

### Q: Are reporting agents shared or project-specific?

**Answer:** Shared. They already resolve project context dynamically via workspace config. They work from any folder.

### Q: What about chains?

**Answer:** All chains are universal. They orchestrate generic agents. The project-specific behavior emerges from context (AGENTS.md) and pattern skills — not from the chain definition.

---

## Migration Phases

### Phase 1: Foundation (Day 1)
1. Create `~/.pi/agent/skills/` and `~/.pi/agent/agents/` folders
2. Create pattern skills (start with `cqrs-dotnet` and `service-layer-dotnet`)
3. Update `~/.pi/agent/settings.json` to reference archon skills path
4. **Test:** Run pi from archon, confirm skills still work

### Phase 2: First Project — Nutrient Analysis (Day 2)
1. Create `C:/Cargill/.pi/settings.json` with sessionDir
2. Create `C:/Cargill/AGENTS.md` from existing context.md
3. Move `na-story-writer` skill to `C:/Cargill/.pi/skills/`
4. Copy shared agents to `~/.pi/agent/agents/` (keep originals in archon as backup)
5. **Test:** `cd C:/Cargill && pi` → verify agents load, skills discovered, sessions isolated

### Phase 3: Refactor Core Agents (Day 3)
1. Rewrite `api-worker.md` to be generic (reads context, loads skill)
2. Rewrite `ui-worker.md` similarly
3. Rewrite `api-test-writer.md` and `ui-test-writer.md`
4. **Test:** Run feature-implementation chain from `C:/Cargill/`, verify it follows CQRS

### Phase 4: Second Project — Brewery Management (Day 4)
1. Create `C:/Projects/BreweryManagement/.pi/settings.json`
2. Create `AGENTS.md` for BMS
3. Create `service-layer-dotnet` skill
4. **Test:** Run api-worker from BMS folder, verify it follows service pattern (NOT CQRS)

### Phase 5: Cleanup (Day 5)
1. Remove duplicates from archon
2. Verify all projects work independently
3. Archive old archon `.pi/agents/` (git branch or backup)
4. Document the new structure in archon README

### Rollback Strategy
- Keep archon `.pi/agents/` intact until Phase 5
- Git commit before each phase
- If any project breaks: `cd archon && pi` still works as before
- Phase migration: if Phase 4 fails, Phase 2 still works independently

---

## Summary of Separation of Concerns

| Component | Defines | Lives in |
|-----------|---------|----------|
| **Agent** (`.md`) | HOW to work (process, tools, quality gates) | `~/.pi/agent/agents/` |
| **AGENTS.md** | WHAT this project is (context, conventions, which patterns) | Project root |
| **workspace.yaml** | WHERE things are (repos, paths, destinations) | Project root or archon/configs/ |
| **Pattern Skill** | WHICH patterns to follow (detailed implementation recipes) | `~/.pi/agent/skills/` |
| **Project Skill** | Project-unique capabilities (e.g., NA story writer) | Project `.pi/skills/` |
| **Settings** | Runtime config (models, sessions, packages) | `~/.pi/agent/settings.json` + project `.pi/settings.json` |
