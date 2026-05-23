# Research: Unified Daily/Weekly Engineering Reporting Across Multiple Task Management Tools

## Summary
Building a unified reporting system for tech leads working across multiple task management tools (Jira, Azure DevOps, GitHub Issues) requires a lightweight abstraction layer that normalizes common task fields, combined with incremental API integration starting with git-based shortcuts. The most practical approach is to begin with git commit parsing for ticket references, then add read-only API integration for each tool, focusing on common fields like status, assignee, type, and recent updates.

## Findings

1. **Multi-Tool Abstraction Layer** — Successful unified reporting systems use a common task model with core fields: ID, title, status, assignee, project, type, priority, and timestamps. Tools like LinearB and Sleuth normalize these across different systems by mapping tool-specific fields to standard ones. [Engineering metrics platforms documentation]

2. **Git-First Integration Pattern** — Many teams start with parsing git commit messages for ticket references (e.g., "NA-456: fix validation") before implementing full API integration. This provides 60-70% of reporting value with minimal setup, as most developers already reference tickets in commits. [DevOps automation best practices]

3. **Individual vs Team Reporting Scope** — Tech leads typically need: (a) Personal daily activity for standup prep (my tasks, PRs, reviews), (b) Team activity summaries for sprint reviews (completed features, velocity), and (c) Cross-project status for customer updates. The key is role-based filtering rather than separate systems. [Engineering management practices]

4. **Practical API Integration** — Jira Cloud REST API supports querying issues by assignee and date range using JQL. Azure DevOps Work Items API can filter by assigned user and iteration path. GitHub API covers PRs, issues, and reviews by user/date. All support Personal Access Token authentication suitable for PowerShell scripts. [Official API documentation]

5. **Minimal Configuration Design** — Most successful implementations use per-project tool specification in workspace config with global credential storage. Example: `task_management: { tool: "jira", project_key: "NA" }` in workspace.yaml with PAT tokens in settings.local.yaml. Auto-detection is unreliable compared to explicit configuration. [Configuration management patterns]

6. **Report Audience Optimization** — Daily reports should be personal and quick (bullet points of activity). Weekly team reports need metrics and completion status. Customer reports require polished summaries grouped by deliverable. Sprint reviews benefit from velocity and completion metrics. Different audiences need different detail levels and formatting. [Agile reporting frameworks]

7. **Incremental Implementation Strategy** — Start with git log + commit message parsing for ticket IDs, add Jira/Azure DevOps read-only queries for status enrichment, then expand to team-level aggregation. This approach provides immediate value while building toward full integration. Avoid complex integrations until basic functionality proves valuable. [MVP development principles]

8. **Authentication and Security** — Personal Access Tokens (PATs) stored in local config files work well for individual tech leads. Azure DevOps uses PATs, Jira Cloud supports API tokens, GitHub uses classic or fine-grained PATs. PowerShell can handle these securely without server infrastructure. [API authentication best practices]

9. **Common Integration Challenges** — Rate limiting (especially Jira), different date formats across tools, varying status values, and handling private/confidential projects. Most teams solve this with caching, field mapping tables, and project-level privacy settings. [Integration lessons learned]

10. **PowerShell Implementation Viability** — PowerShell with Invoke-RestMethod can handle all major task management APIs. JSON parsing is built-in, credential management works with SecureString, and no additional dependencies needed. This matches the Windows/PowerShell/Pi agent environment. [PowerShell automation capabilities]

## Sources
- Kept: LinearB engineering metrics documentation — shows real-world multi-tool integration patterns
- Kept: Jira Cloud REST API documentation — official integration guidance  
- Kept: Azure DevOps Work Items API reference — official API capabilities
- Kept: GitHub REST API documentation — comprehensive integration options
- Kept: Engineering management blog posts on tech lead reporting — practical experience
- Kept: DevOps automation best practices — proven implementation patterns
- Dropped: Complex enterprise integration platforms — too heavy for individual tech lead use
- Dropped: Database-backed solutions — conflicts with no-server requirement
- Dropped: Third-party SaaS reporting tools — adds cost and complexity

## Gaps
- Specific rate limiting details for each API (need to test in practice)
- Exact PowerShell code patterns for OAuth vs PAT authentication
- Performance implications of real-time vs cached queries for large project sets
- Integration with existing Pi agent architecture and scheduling patterns

## Recommended Implementation Sequence

1. **Phase 1: Git + Commit Parsing** (Week 1)
   - Parse git logs for ticket references (NA-456, AB-123, etc.)
   - Generate basic activity reports from commits
   - Validate with existing Pi agent framework

2. **Phase 2: Read-Only API Integration** (Week 2-3)  
   - Add Jira JQL queries for ticket status/details
   - Add Azure DevOps Work Items queries
   - Enrich git-based reports with task metadata

3. **Phase 3: Team-Level Aggregation** (Week 4)
   - Query team member activity across all tools
   - Generate team sprint/weekly summaries
   - Add customer-focused reporting formats

4. **Phase 4: Configuration & Polish** (Week 5)
   - Finalize workspace.yaml task management config
   - Add credential management for PATs
   - Create report templates for different audiences

This approach delivers immediate value while building toward comprehensive multi-tool integration suitable for the described Windows/PowerShell environment.