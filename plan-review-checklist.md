# Implementation Plan

## Goal
Add a diff-aware code review checklist generator agent that analyzes changed files between git branches and produces targeted review items based on project tech stacks and file types.

## Tasks

### 1. **Create get-git-diff-files.ps1 utility script**
   - File: `scripts/get-git-diff-files.ps1`
   - Changes: New PowerShell script with parameters: RepoPath, BaseRef, CompareRef, LastN
   - Functionality:
     - Run `git diff --name-only {base}..{compare}` to get changed files
     - Run `git diff --stat {base}..{compare}` to get statistics  
     - Categorize files by extension: .cs, .ts, .tsx, .jsx, .bicep, .csproj, package.json, .sql
     - Sub-categorize by path patterns: Controllers/, Commands/, Queries/, Handlers/, Migrations/, Tests/, components/, services/, etc.
     - Return JSON output with files, categories, and stats
   - Acceptance: Script returns categorized file list for nutrient-analysis main..feature branch

### 2. **Create review-checklist agent**
   - File: `.pi/agents/review-checklist.md`
   - Changes: New agent with frontmatter and system prompt
   - Configuration:
     - model: `github-copilot/claude-sonnet-4`
     - tools: `read, bash, grep, find, ls, write`
     - inheritProjectContext: `true`
     - systemPromptMode: `replace`
   - Functionality:
     - Parse input patterns: "project, compare main..branch", "project, last N commits", "project, branch: name"
     - Use resolve-config.ps1 to get project config and repos
     - Call get-git-diff-files.ps1 for each repo
     - Read context.md to understand project tech stack patterns
     - Generate targeted checklist based on changed file types and project patterns
     - Apply priority system: 🔴 Critical → 🟡 Architecture → 🟢 Quality
     - Cap at 15-20 items total
   - Acceptance: Agent generates appropriate checklists for Cargill (.NET/CQRS/Angular) and Armada (React/MediatR) patterns

### 3. **Implement file-type specific checklist rules**
   - File: `.pi/agents/review-checklist.md` (within system prompt)
   - Changes: Embed comprehensive checklist rules for each file type:
     - .NET Controllers: [Authorize], validation, HTTP patterns
     - CQRS Commands/Queries: immutability, naming, validation placement
     - CQRS Handlers: CDS-CQRS vs MediatR patterns, async/await, error handling
     - EF Migrations: reversibility, data safety, indexes
     - Angular Components: CDS-UI-Library usage, OnPush, lazy loading
     - React Components: hooks rules, state management
     - Infrastructure (.bicep): secrets, naming, validation
     - Dependencies: security, intentionality, lock files
     - Tests: coverage, naming conventions
   - Cross-repo checks when multiple repos changed
   - Acceptance: Different file types generate appropriate, specific checklist items

### 4. **Create review checklist template documentation**
   - File: `templates/review-checklist.md`
   - Changes: Document the agent usage, examples, and output format
   - Content:
     - Usage patterns and examples
     - Input format options
     - Output format specification with frontmatter
     - File type categorization explanation
     - Priority system documentation (🔴 🟡 🟢)
   - Acceptance: Template clearly explains how to use the agent and what output to expect

### 5. **Update README.md with new agent**
   - File: `README.md`
   - Changes: Add review-checklist to agents table with description and usage examples
   - Content:
     - Agent description in main agents list
     - Usage examples in Quick Start section
     - Reference to template documentation
   - Acceptance: README includes review-checklist with clear usage examples

### 6. **Update setup documentation**
   - File: `docs/setup.md`
   - Changes: Add code review section explaining the feature
   - Content:
     - What the code review checklist generator does
     - When to use it (before PR creation, during reviews)
     - Example usage for different input patterns
   - Acceptance: Setup docs explain the code review workflow

### 7. **Update agent development documentation**
   - File: `docs/agent-development.md`
   - Changes: Add review-checklist template to template table
   - Content: Update template listing with new review-checklist.md template
   - Acceptance: Agent development guide references the new template

### 8. **Update validation script**
   - File: `scripts/validate-setup.ps1`
   - Changes: Add check for get-git-diff-files.ps1 existence
   - Content: Add validation line in Scripts section for the new utility script
   - Acceptance: validate-setup.ps1 checks for the new script and passes

## Files to Modify
- `README.md` - add review-checklist agent to table and examples
- `docs/setup.md` - add code review section  
- `docs/agent-development.md` - update template table
- `scripts/validate-setup.ps1` - add get-git-diff-files.ps1 check

## New Files
- `scripts/get-git-diff-files.ps1` - git diff analyzer utility
- `.pi/agents/review-checklist.md` - main code review checklist generator agent
- `templates/review-checklist.md` - usage documentation and examples

## Dependencies
1. Task 1 (utility script) has no dependencies
2. Task 2 (agent) depends on Task 1 (script) and existing resolve-config.ps1
3. Task 3 (checklist rules) is part of Task 2
4. Tasks 4-8 (documentation) depend on Tasks 1-2 being complete

## Risks

1. **Git command variations**: Different git versions might have slight output differences
   - Mitigation: Test script across different environments, use standard git commands

2. **File path pattern matching**: Project structures might vary from expected patterns
   - Mitigation: Make patterns configurable, handle edge cases gracefully, read actual context.md

3. **Checklist overload**: Generated lists might be too long despite 15-20 item cap
   - Mitigation: Implement strict prioritization, focus on high-impact items, group related items

4. **Project-specific pattern detection**: Logic might not correctly identify Cargill vs Armada patterns
   - Mitigation: Explicitly read and parse context.md, have fallback generic patterns

5. **Branch/ref resolution**: Branch names might not exist or be ambiguous
   - Mitigation: Use git commands that fail gracefully, provide clear error messages

6. **Multi-repo coordination**: Handling projects with many repos efficiently
   - Mitigation: Process repos in parallel where possible, skip repos with no changes

7. **PowerShell execution policy**: Script might not run on restricted machines
   - Mitigation: Use `-ExecutionPolicy Bypass` pattern consistently like other scripts

8. **Large diff handling**: Very large changes might overwhelm the system
   - Mitigation: Add file count limits, summarize when too many files changed

## Critical Validation Points

- Test agent with both Cargill project (nutrient-analysis) and Armada project (brewery-management)
- Verify checklist items are specific to actual changed file types
- Confirm priority ordering works correctly (Critical → Architecture → Quality)
- Validate script works with various git ref patterns (branch names, commit hashes, tag ranges)
- Test cross-repo change detection for projects with multiple repositories
- Verify integration with existing resolve-config.ps1 and workspace.yaml structure