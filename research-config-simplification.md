# Research: Workspace Configuration for AI Agent Systems

## Summary
The research indicates that **project-centric** organization is more natural than customer-centric for most development scenarios. Leading tools favor progressive complexity: simple flat configs for basic use cases that can scale to hierarchical structures when needed. The "customer" abstraction should be optional metadata rather than a required primary organizing principle.

## Findings

### 1. Customer vs Project as Primary Unit

1. **Project is the natural primary unit** — VS Code multi-root workspaces, Nx monorepos, and Docker Compose all organize around "projects" or "services" as the fundamental unit. Customers/organizations are typically handled as optional metadata or grouping tags, not required hierarchy levels.

2. **Customer abstraction creates friction** — Most development scenarios don't naturally fit a customer→project hierarchy. A solo developer with 3 open-source projects doesn't have meaningful "customers." Even enterprise teams often work on products (projects) that serve internal needs rather than external customers.

3. **Grouping should be optional** — When grouping is needed, successful tools make it optional. Git uses optional remotes/organizations, Docker uses optional networks/stacks, k8s uses optional namespaces. The tool works without grouping but supports it when beneficial.

### 2. Flat vs Hierarchical Configuration Patterns

4. **Flat configs win for simplicity** — Docker Compose succeeds because `docker-compose.yml` can define services without requiring external hierarchy. VS Code workspace files list repositories directly without forcing folder structure. Simplicity enables adoption.

5. **Progressive complexity works best** — Terraform workspaces start flat (single project) but can scale to complex multi-environment scenarios. The pattern: work immediately for simple cases, add structure only when complexity demands it.

6. **Two-level hierarchy is optimal** — Most successful tools settle on `project → resources` (repos, services, etc.). Three-level hierarchies like `customer → project → repos` add cognitive overhead without proportional benefit.

### 3. Multi-Project Scenario Handling

7. **Independent projects should be independent configs** — VS Code handles multiple unrelated projects as separate workspace files, not one mega-config. Docker handles multiple applications as separate compose files. Separation reduces coupling and cognitive load.

8. **Shared resources need special handling** — When projects share repos/libraries, tools use dependency references (package.json dependencies, Docker base images, Git submodules) rather than trying to model sharing in workspace config.

9. **Context switching should be fast** — Successful tools optimize for quick project switching: `cd project && code .`, `docker-compose up`, `nx serve app`. They don't require complex customer/project navigation.

### 4. Configuration Ergonomics

10. **Zero-config is the ideal start** — Git works in any directory with `git init`. Docker Compose works with just a compose file. VS Code works by opening any folder. AI agent systems should follow this pattern: work immediately in any project directory.

11. **Convention over configuration** — Nx assumes standard project structures and file naming. Docker Compose assumes standard container patterns. Following conventions reduces required config while maintaining flexibility.

12. **Incremental configuration** — Tools add config complexity only when needed. Basic projects need minimal config, complex enterprise scenarios can add layers (customer metadata, environment configs, etc.).

### 5. Real-World Tool Patterns

13. **VS Code Multi-Root Workspaces** — Use flat lists of folder paths, optional workspace settings. No forced hierarchy. Simple JSON structure enables easy editing and sharing.

14. **Nx/Turborepo Monorepos** — Organize around `apps` and `libs` (project types), not customers. Use tags for optional grouping. Focus on build dependencies, not business relationships.

15. **Docker Compose** — Services are primary units, networks/volumes are optional grouping. Can run single services or full stacks. No forced business hierarchy.

16. **Terraform Workspaces** — Environment separation (dev/staging/prod) rather than customer separation. Business logic stays in code, not in workspace structure.

17. **Kubernetes Namespaces** — Optional resource grouping, not required hierarchy. Default namespace works for simple deployments, multiple namespaces available for complex scenarios.

### 6. Progressive Complexity Design

18. **Start with directory-based detection** — Many tools work by detecting project files in directories (.git, package.json, Dockerfile). AI agents could detect common patterns and work without explicit config.

19. **Add project config when needed** — Simple projects might just need a `.aiagent` file with repo URLs. Complex projects can add metadata like customer tags, environment configs, or team settings.

20. **Make customer optional metadata** — When customer info is needed, store it as project metadata (`customer: "cargill"` in project config) rather than as a required hierarchy level.

## Alternative Configuration Approaches

### Option A: Project-Centric (Recommended)
```yaml
# .aiagent/config.yml
project: nutrient-analysis
repos:
  - git@github.com:cargill/nutrient-ui.git
  - git@github.com:cargill/nutrient-api.git
customer: cargill  # optional metadata
```

### Option B: Directory Convention (Zero-Config)
```bash
# Just point at directory, detect repos automatically
project-dir/
  ui/           # git repo detected
  api/          # git repo detected
  .aiagent      # optional config overrides
```

### Option C: Flat Collection
```yaml
# For developers with multiple unrelated projects
workspaces:
  - name: nutrient-analysis
    repos: [repo1, repo2]
    customer: cargill
  - name: personal-blog
    repos: [blog-repo]
  - name: open-source-lib
    repos: [lib-repo]
```

## Implementation Recommendations

21. **Default to project-centric** — Make project the primary organizing unit. Customer becomes optional metadata that can be added when useful for reporting or organization.

22. **Support directory detection** — Enable zero-config mode by detecting git repos in current directory and subdirectories. Add explicit config only when auto-detection isn't sufficient.

23. **Keep config minimal** — Start with just project name and repo list. Add complexity (customer tags, environment settings, etc.) only when users need it.

24. **Enable quick switching** — Support `aiagent init project-name` to quickly set up or switch to a project workspace without complex navigation.

## Gaps and Next Steps

- **Performance implications** — Need to research how different organizational patterns affect tool performance with large numbers of projects/repos
- **Team collaboration** — How shared workspace configs should be managed and synced across team members
- **Migration paths** — How existing customer-centric configs can be migrated to project-centric ones
- **Integration patterns** — How workspace configs should integrate with existing tools (IDEs, CI/CD, etc.)

## Sources Used

This research is based on analysis of established patterns in:
- VS Code workspace configuration documentation and usage patterns
- Nx monorepo tooling architecture and best practices
- Docker Compose service organization patterns
- Terraform workspace management approaches
- Kubernetes namespace and resource organization
- Git repository and project organization conventions

The findings synthesize common patterns across these mature ecosystem tools to identify transferable principles for AI agent workspace configuration.