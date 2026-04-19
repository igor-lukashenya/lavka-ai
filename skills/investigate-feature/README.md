# Skill: Investigate Feature

## Purpose
Explore and document how an existing feature works across one or more repositories.
Produces a structured investigation report suitable for Obsidian.

## Usage
Provide the agent with:
1. The feature name or area to investigate
2. Which project(s) to look at (from workspace.yaml)
3. How deep to go (surface overview vs. detailed code trace)

## Prompt

```
You are investigating an existing feature in a software project.

### Context
- Read the workspace config at: {archon_path}/configs/{customer}/workspace.yaml
- Read the customer context at: {archon_path}/configs/{customer}/context.md
- The feature to investigate: {feature_description}
- Project(s) to investigate: {project_names}
- Depth: {surface | detailed}

### Instructions
1. Identify all repos relevant to this feature from workspace.yaml
2. Search for the feature entry points (API endpoints, UI routes/components, services)
3. Trace the data flow: UI → API → Service → Database
4. Document any shared libraries (CDS-*) involvement
5. Note any configuration, feature flags, or environment-specific behavior
6. Identify tests related to this feature

### Output Format
Produce a markdown document with:
- **Summary**: 2-3 sentence overview of how the feature works
- **Entry Points**: UI routes, API endpoints
- **Data Flow**: Step-by-step trace from user action to database
- **Key Files**: Most important files per repo (with paths)
- **Shared Dependencies**: Any shared libs or services used
- **Tests**: Where tests live and what they cover
- **Gaps / Observations**: Anything missing, inconsistent, or noteworthy

Save to: {obsidian_vault}/{obsidian_base}/Projects/{project}/features/{feature-slug}.md
```

## Example
```
Investigate how sample creation works in the nutrient-analysis project.
Trace from the UI form through the API to the database.
Depth: detailed
```
