# Weekly Status Template

> **Used by**: `.pi/agents/weekly-status.md` | `/run weekly-status`

## Output Location

`{vault_path}/{obsidian_base}/Weekly Status/{PREFIX} Weekly Report {YYYY-MM-DD}.md`

Where `{PREFIX}` is `task_management.status_prefix` (e.g., NA, GAL, DE) and `{YYYY-MM-DD}` is Friday's date.

## Format — CRITICAL: Must Match Existing Reports

**No frontmatter. No headers. Just bullet points.**

```
- **Feature or Work Area Name:** Polished prose description of what was accomplished this week. Focus on business value and deliverables, not implementation details. Synthesize multiple related commits into coherent summaries.
- **Another Feature Name:** Another polished description explaining what was delivered and its impact.
- **Bug Fixes:** Summary of bugs fixed with brief explanations of what was wrong and how it was resolved.
```

## Format Rules

- Each bullet: `- **Bold Feature Name:**` followed by prose
- Group related tickets/commits under one feature heading
- Past tense, professional tone
- Focus on WHAT was delivered, not HOW
- No ticket IDs, no commit hashes, no technical jargon
- No frontmatter, no YAML, no markdown headers, no tables
- 2-4 sentences per bullet maximum

## Example (from actual report)

```
- **LIFT to NA Integration: Sample Registration:** Significant progress was made on the integration with LIFT. This included setting up provider-to-species-type mapping, adding LIFT-specific sample fields, creating the initial sample processing handler, and building a material mapping matrix with full management endpoints.
- **UI Shared Packages:** The shared text editor component was migrated to the shared UI library with Storybook support and successfully integrated into the main application.
- **Bug Fixes:** A problem with lab creation for a specific provider was resolved, and zero values are now correctly accepted during manual data import.
```
