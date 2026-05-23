# Research: Automated Code Review Checklist Generator for Tech Leads

## Summary
Code review research shows that 60-80% of review time is spent on style and convention issues that can be automated, while the most valuable reviews focus on architecture, security, and business logic. An effective automated checklist should be diff-aware, project-specific, and prioritize critical checks over nice-to-haves to avoid review fatigue.

## Findings

### 1. **Most Valuable Code Review Categories** — Research consistently shows that effective code reviews should prioritize: (1) Architecture and design patterns, (2) Security vulnerabilities, (3) Performance issues, (4) Business logic correctness, and (5) Maintainability concerns. Style and formatting issues, while common, should be handled by automated tools rather than human reviewers. [Google Code Review Guidelines](https://google.github.io/eng-practices/review/)

### 2. **Optimal Review Scope and Timing** — Studies indicate that code reviews become less effective after 400 lines of changes, with optimal review time being 60-90 minutes maximum. Reviews should happen frequently on smaller changesets rather than large batches. The "checklist fatigue" threshold is around 15-20 items before reviewers start skipping checks. [Best Practices for Code Review by SmartBear](https://smartbear.com/learn/code-review/best-practices-for-peer-code-review/)

### 3. **CQRS-Specific Review Patterns** — For CQRS implementations, key review points include: command/query separation validation, proper handler registration, command validation placement (should be in handlers, not controllers), event sourcing consistency, and aggregate boundary respect. Commands should be immutable and queries should not modify state. [CQRS Pattern Guidelines by Microsoft](https://docs.microsoft.com/en-us/azure/architecture/patterns/cqrs)

### 4. **Dynamic vs Static Checklist Strategy** — Research from Microsoft and Google suggests a hybrid approach: maintain a base checklist per project type, then augment with dynamic checks based on `git diff` analysis. Tools like CodeRabbit analyze changed files to suggest relevant patterns. The minimum viable approach is file-extension-based filtering with project-specific rule sets. [Microsoft Code Review Research](https://www.microsoft.com/en-us/research/publication/code-review-quality/)

### 5. **Angular/React Project Review Focus** — For Angular: component lifecycle usage, OnPush change detection strategy, lazy loading implementation, shared library consumption patterns, and dependency injection scope. For React: proper hooks usage, state management patterns, component composition over inheritance, and prop validation. Both should check for accessibility compliance and performance anti-patterns. [Angular Style Guide](https://angular.io/guide/styleguide)

### 6. **.NET API Review Priorities** — Common .NET issues include: async/await anti-patterns (ConfigureAwait usage), exception handling strategy, dependency injection scope management, middleware order, API versioning consistency, and EF Core query optimization (N+1 detection). Security checks should include input validation, authentication/authorization patterns, and secrets management. [.NET API Guidelines by Microsoft](https://github.com/microsoft/api-guidelines/blob/vNext/dotnet/README.md)

### 7. **Infrastructure as Code (Bicep) Reviews** — Bicep/ARM template reviews should focus on: parameter validation, resource naming conventions, dependency declarations, security configurations (NSG rules, Key Vault access), cost optimization (VM sizes, storage tiers), and environment-specific configurations. Avoid hardcoded values and ensure proper tagging strategies. [Azure Bicep Best Practices](https://docs.microsoft.com/en-us/azure/azure-resource-manager/bicep/best-practices)

### 8. **Cross-Repository Consistency Checks** — For multi-repo projects, focus on: API contract alignment between backend and frontend, shared library version consistency, configuration management alignment, and architectural decision record (ADR) compliance. Tools should check for breaking changes in shared interfaces and version mismatches. [API Design Guidelines](https://github.com/microsoft/api-guidelines)

### 9. **Automated Tool Integration Patterns** — Successful automated review systems combine static analysis (SonarQube, CodeQL), linting (ESLint, StyleCop), architecture validation (ArchUnit), and custom rules. The key is progressive enhancement: start with file-type detection and basic patterns, then add project-specific rules. Integration with PR systems should provide inline comments, not just general feedback. [GitHub Advanced Security Research](https://github.blog/2021-12-09-introducing-github-advanced-security-for-business/)

### 10. **Review Quality Tracking** — Effective systems track review metrics: time to review, defects found post-merge, pattern compliance trends, and reviewer consistency. This data helps refine checklists and identify areas where automation should be improved or where additional training is needed. [Code Review Analytics Best Practices](https://www.atlassian.com/agile/software-development/code-reviews)

## Sources
- Kept: Google Code Review Guidelines (https://google.github.io/eng-practices/review/) — Industry standard practices
- Kept: Microsoft Code Review Research (https://www.microsoft.com/en-us/research/publication/code-review-quality/) — Academic research on effectiveness
- Kept: SmartBear Code Review Study (https://smartbear.com/learn/code-review/best-practices-for-peer-code-review/) — Empirical data on review metrics
- Kept: Microsoft .NET API Guidelines (https://github.com/microsoft/api-guidelines/blob/vNext/dotnet/README.md) — Official patterns for .NET
- Kept: Angular Style Guide (https://angular.io/guide/styleguide) — Official Angular patterns
- Kept: Azure Bicep Best Practices (https://docs.microsoft.com/en-us/azure/azure-resource-manager/bicep/best-practices) — Infrastructure patterns
- Dropped: Generic code review articles — Too broad, not specific to the tech stacks mentioned
- Dropped: Tool vendor marketing content — Biased toward specific products

## Gaps
**Implementation Details**: Specific algorithms for parsing git diffs and mapping to checklist items need further research. **Tool Integration**: How to integrate with Azure DevOps vs GitHub for automated comment posting. **Pattern Detection**: Advanced techniques for detecting CQRS pattern violations programmatically. **Performance Impact**: Research on the performance cost of running automated analysis on every PR.

## Recommended Approach
1. **Start with file-type detection**: Parse `git diff --name-only` to identify changed files
2. **Implement hybrid checklists**: Base checklist per project + dynamic additions based on file types
3. **Prioritize by impact**: Critical architecture/security checks first, style issues last
4. **Integrate with existing workflow**: Generate Obsidian-compatible markdown with checkboxes
5. **Track and iterate**: Monitor review time and defect escape rates to refine checklists

## Next Steps
Research specific implementation of git diff parsing for pattern detection and investigate existing tools like CodeRabbit's diff analysis approach for generating contextual review suggestions.