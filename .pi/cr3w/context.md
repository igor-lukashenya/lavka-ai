# CR3W

## Overview
CR3W (crew) is a Pi package providing shared development skills, prompts, agents, and multi-step workflow chains. It targets .NET CQRS, React, and Angular projects with interactive onboarding and weekly reporting.

## Tech Stack
- **Runtime**: TypeScript (Pi extension)
- **Content**: Markdown (skills, prompts, agents, chains)
- **Package system**: Pi native package (npm/git installable)
- **Dependencies**: Zero runtime deps (peer deps provided by Pi)

## Key Patterns
- Extension registers commands (/cr3w:*) and the cr3w_resolve tool
- Prompt templates reference agents via cr3w_resolve -> read pattern
- Chains define multi-step workflows as sequential agent steps
- Skills provide on-demand domain knowledge (CQRS, React, Angular, testing)
- Project config lives in each project (.pi/cr3w/), not centrally

## Structure
- `extensions/cr3w/index.ts` - commands, tool, event handlers
- `skills/` - 7 skills (auto-discovered by Pi)
- `prompts/` - 20 prompt templates (invoked with /name)
- `agents/` - 28 agent instruction sets (loaded by prompts)
- `chains/` - 14 chain definitions (multi-step recipes)
- `templates/` - project scaffolding for onboarding

## Active Initiatives
- Package restructure (from PowerShell scripts to native Pi package)
- Marketplace-style distribution model
