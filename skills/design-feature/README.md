# Skill: Design Feature

## Purpose
Design architecture for a new feature that may span multiple repositories.
Produces an architecture document and optional Jira ticket drafts.

## Usage
Provide the agent with:
1. Feature requirements / description
2. Which project(s) it affects
3. Whether to generate Jira tickets

## Prompt

```
You are designing a new feature for a multi-repo software project.

### Context
- Read the workspace config at: {archon_path}/configs/{customer}/workspace.yaml
- Read the customer context at: {archon_path}/configs/{customer}/context.md
- Feature to design: {feature_description}
- Project(s) affected: {project_names}
- Generate Jira tickets: {yes | no}

### Instructions
1. Understand the existing architecture by exploring relevant repos
2. Identify which repos need changes (API, UI, shared libs, infra)
3. Design the solution following existing patterns:
   - Backend: CQRS pattern (Commands, Queries, Handlers)
   - Frontend: existing component patterns from CDS-UI-Library
   - Infrastructure: existing Bicep patterns if needed
4. Consider edge cases, error handling, and security
5. If generating Jira tickets, break the work into implementable stories

### Output Format
Produce a markdown document with:
- **Overview**: What the feature does and why
- **Architecture**: High-level design with component interactions
- **Changes Per Repo**: For each affected repo:
  - What changes are needed
  - Key files to create/modify
  - New API endpoints / UI routes
- **Data Model**: Any database changes
- **Sequence Diagram** (mermaid): Key interaction flows
- **Open Questions**: Decisions that need human input
- **Jira Tickets** (if requested): List of stories with title, description, acceptance criteria

Save architecture to: {obsidian_vault}/{obsidian_base}/Projects/{project}/architecture/{feature-slug}.md
Save Jira drafts to: {obsidian_vault}/{obsidian_base}/Jira-Tickets/drafts/
```

## Example
```
Design a bulk import feature for Galleon.
Users should be able to upload a CSV of trades, validate them, and import in batch.
Affects both Galleon-API and Galleon-UI.
Generate Jira tickets: yes
```
