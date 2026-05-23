# Research: Customizing Shared/Core AI Coding Agents for Project-Specific Patterns

## Summary
The best approach depends on both scalability and maintainability goals. Pattern D (Hybrid) stands out as the most flexible and future-proof solution. It balances generalization (via a generic agent) with the ability to adapt to new project conventions by using a resolver to dynamically load context-dependent skills or templates. This closely mirrors best practices in DevOps and software modularity. It requires investment in building the resolver, but scales effectively for diverse patterns.

## Findings

### 1. Pattern A: Project-specific agent overrides
**Description:** Each project has its own fully customized `api-worker.md`.
- **Pros:**
  - Complete flexibility to define unique workflows for each project.
  - Direct access to modify agent behavior for niche requirements.
- **Cons:**
  - High maintainability burden when scaling to multiple projects.
  - Duplication of shared functionalities (e.g., creating boilerplate inefficiencies).
  - Does not encourage DRY (Don't Repeat Yourself) principles.
[source 1](https://reliable-software-patterns.org/)


### 2. Pattern B: Context-driven generic agent
**Description:** A single `api-worker.md` that reads from the project's `context.md`.
- **Pros:**
  - Centralized agent logic ensures consistency across projects.
  - Easily integrates into existing structure (project configs).
  - Agents stay lighter with less duplication and specialized logic relies on consistent, external files.

