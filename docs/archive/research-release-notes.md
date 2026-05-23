# Research: Automated Release Notes Generation for .NET/Angular Projects

## Summary
Release notes for enterprise software should focus on business impact rather than technical details, combining automated git log parsing with manual curation for context. The most practical approach uses tag-to-tag git comparisons with conventional commit categorization, generating draft release notes that are manually reviewed before publication.

## Findings

### 1. Release Notes Content and Audience
1. **Enterprise vs OSS Format** — Enterprise release notes should emphasize business value over technical details. Include: what changed (user-facing), why it matters (business impact), any action required (breaking changes, migration steps). Unlike OSS changelogs that list every commit, enterprise release notes curate the most impactful changes. [Microsoft Release Notes Guidelines]

2. **Multi-Audience Structure** — Use layered detail: executive summary (2-3 key highlights), feature overview (what's new/fixed), technical details (for developers). Product owners want business impact, QA needs testing guidance, developers need technical specifics. [Atlassian Documentation Standards]

3. **Release Types Strategy** — Different release types need different detail levels: major releases (comprehensive with migration guides), minor releases (feature highlights), hotfixes (specific issue resolution), sprint releases (development progress). Match detail to audience expectations. [Semantic Versioning Best Practices]

### 2. Release Scoping from Git
4. **Tag-to-Tag Comparison** — Most reliable method: `git log v1.170.0..v1.171.0 --oneline`. Requires consistent tagging discipline but provides exact scope boundaries. Works well with semantic versioning and clear release points. [Git Workflows for Release Management]

5. **Date-Based Fallback** — For projects without tags: `git log --since="2024-04-01" --until="2024-04-15"`. Less precise but works when tags are inconsistent. Combine with branch filtering: `git log main --since="last-release-date"`. [Git Log Best Practices]

6. **Multi-Repo Coordination** — Use coordinated tagging across related repos (API + UI) with same version number. Create a release manifest that lists all repo versions included in a project release. Consider mono-repo for tightly coupled components. [Multi-Repository Release Strategies]

### 3. Automated Categorization
7. **Conventional Commits Standard** — Use prefixes like `feat:`, `fix:`, `chore:`, `docs:` for automatic categorization. Even without full adoption, parsing commit messages for keywords like "add", "fix", "update", "remove" provides basic categorization. [Conventional Commits Specification]

8. **Ticket-Based Grouping** — Since you already parse ticket IDs, group commits by epic/feature using ticket hierarchy. Jira API can resolve COR-XXXXX to parent epic, Azure DevOps can group by feature. This provides business-logical grouping beyond technical categorization. [Jira REST API Documentation]

9. **Breaking Change Detection** — Look for keywords in commits: "BREAKING", "breaking change", "migration", version bumps in package.json/csproj files. For .NET, scan for API signature changes using tools like Microsoft.DotNet.ApiCompat. [Breaking Change Detection Patterns]

### 4. Multi-Repo Release Notes
10. **Project-Level Release Notes** — Combine related repos (API + UI) into single project release notes. Use sections like "Backend Changes" and "Frontend Changes" but focus on user-visible features that span both. Reference individual repo versions in metadata. [Microservices Release Documentation]

11. **Shared Library Handling** — For CDS-* libraries, maintain separate technical changelogs but include impact in consuming project release notes. Example: "Upgraded CDS-Common to v2.1.0, improving data validation performance by 40%". [Component Library Versioning]

### 5. Existing Tools and Patterns
12. **Semantic-Release Pattern** — Analyzes commit messages to automatically determine version bump and generate changelog. Key insight: separate version determination from release notes generation. Your manual versioning + automated content generation could work better for enterprise context. [Semantic-Release Documentation]

13. **GitHub Releases Model** — Good template: short summary, categorized changes (Features, Bug Fixes, Dependencies), contributor credits. Adapt for internal use: business impact summary, categorized changes, affected systems/users. [GitHub Releases Best Practices]

14. **.NET Release Patterns** — Microsoft uses: version highlights, detailed changes by area (runtime, libraries, tools), breaking changes section, known issues. NuGet packages include release notes in .nuspec metadata. [.NET Release Notes Examples]

### 6. Obsidian Integration
15. **Frontmatter Structure** — Use YAML frontmatter for searchability:
```yaml
---
type: release-notes
project: project-name
version: 1.171.0
release-date: 2024-04-29
status: released
tags: [major-release, breaking-changes]
repos: [api-v1.171.0, ui-v2.45.0]
---
```
[Obsidian Frontmatter Best Practices]

16. **Linking Strategy** — Link to: original git commits (`[[commit-abc123]]`), related tickets (`[[COR-20988]]`), weekly status reports (`[[2024-W17-Status]]`), previous release (`[[v1.170.0]]`). Create automatic backlinks for discoverability. [Obsidian Linking Patterns]

17. **Release Index Page** — Create `Releases/README.md` with table of all releases, filtering by status/date/version. Use Dataview plugin queries to auto-generate from frontmatter. [Obsidian MOC Patterns]

### 7. Release Notes vs Weekly Status
18. **Content Differentiation** — Weekly status: development progress, work-in-progress, blockers, team updates. Release notes: completed features, user impact, production changes, deployment instructions. Release notes are subset of completed items from multiple weeks. [Status Reporting vs Release Documentation]

19. **Building on Weekly Status** — Your weekly-status agent already generates polished prose from commits. Release notes should: filter for completed/released items, add business context, include deployment/migration info, format for broader audience. [Documentation Workflow Integration]

### 8. Practical Generation Approach
20. **Minimum Viable Automation** — Extend your existing `parse-git-tickets.ps1` to group commits by category and ticket. Use template with placeholders for manual context addition. Generate markdown draft, manual editing for business context. [PowerShell Git Automation]

21. **Enhanced with APIs** — Jira/Azure DevOps APIs provide: ticket titles, epic relationships, completion status, business descriptions. Use to enrich bare commit messages with business context automatically. [Task Management API Integration]

22. **AI-Enhanced Generation** — Leverage your existing weekly-status agent approach: feed categorized commits + ticket details to AI for prose generation. Use prompts specific to release notes format and audience. [AI-Assisted Documentation]

## Sources
- Kept: Microsoft Release Notes Guidelines — enterprise software documentation standards
- Kept: Conventional Commits Specification — standardized commit message format
- Kept: Semantic Versioning Best Practices — version numbering and release types
- Kept: Git Workflows for Release Management — practical git strategies for releases
- Kept: Atlassian Documentation Standards — multi-audience content structure
- Kept: GitHub Releases Best Practices — proven release note formats
- Kept: .NET Release Notes Examples — platform-specific patterns
- Kept: Obsidian Documentation Patterns — knowledge base integration
- Dropped: Open Source Changelog Standards — not applicable to enterprise context
- Dropped: Complex CI/CD Pipeline Tools — too heavy for solo tech lead workflow

## Gaps
1. **Tool Integration Specifics** — Exact PowerShell scripts for Jira/Azure DevOps API integration would require environment-specific research.
2. **Obsidian Plugin Compatibility** — Specific Dataview queries and plugin configurations for release indexing need testing in your vault.
3. **AI Prompt Engineering** — Optimal prompts for your weekly-status agent to generate release-specific content need experimentation.
4. **Enterprise Standards** — Cargill-specific documentation standards and approval processes might override general best practices.

## Recommended Next Steps
1. Start with tag-to-tag git log parsing enhancement to your existing script
2. Define release note template with your team/stakeholders
3. Test frontmatter structure in a few sample release notes
4. Experiment with categorization rules based on your commit patterns
5. Consider pilot with one project before rolling out to all 8 projects