# Research: Project-Level Workspace Profiles in AI Coding Agent Setups

## Summary
Implementing project-level workspace profiles for AI coding agents requires adherence to best practices in configuration isolation, inheritance between shared and project-specific toolsets, and activation simplicity. Drawing from established patterns in developer tools like VS Code and AI coding platforms (e.g., ClaudeCode, Continue.dev), a robust setup should: define shared and extensible configuration schemas; leverage directory-aware activation tools such as `direnv` for seamless context switching; and adopt version-controlled agent catalogs for team consistency.

## Findings

### 1. AI Coding Tool Behavior in Workspace-Specific Contexts
1. **Claude Code & Cursor**: These tools primarily focus on single-session contexts. They lack advanced multi-project or workspace-specific agent switching but allow configuration for specific files or codebases. [Source](https://anthropic.com)
2. **Continue.dev**: This offers broader support for multi-repo setups and context propagation. Developers can define configurations at the repo level to load specific project parameters. [Source](https://continue.dev/docs)
3. **Aider**: Aider explicitly supports isolated sessions per repo, employing tracking history and goals on a per-repo basis. [Source](https://aider.io)
4. **Windsurf & Cline**: Focus on simple model/agent pairing but do not currently demonstrate strong multi-project switching capabilities. [Source](https://github.com/windsurf-ai)

### 2. Best Practices from Developer Tooling
1. **VS Code Workspace Configs**: Extensions, settings, and tasks can be scoped to a workspace, allowing project-specific and shared configuration inheritance. A `.code-workspace` file is often used. [Source](https://code.visualstudio.com/docs)
2. **JetBrains Configurations**: JetBrains IDEs enable run/debug configurations per-project, with templates to define shared or project-specific options. [Source](https://www.jetbrains.com/help)
3. **Direnv/Autoenv**: Tools such as `direnv` allow `.envrc` files in specific directories to conditionally set environment variables per project. Ideal for activating configurations automatically. [Source](https://direnv.net/docs)

### 3. Shared vs. Project-Specific Agent Management
1. **Monorepo Setup**: Use a centralized "agent registry" (a YAML or JSON file) for shared agent definitions, allowing project overrides at a repo-level (inheritance pattern). [Example](https://github.com/sourcegraph)
2. **Multi-Repo Setup**: Each repo maintains its `.ai-config.json` but leverages hooks to pull "shared rules" from the developer’s home directory or a centralized repo via `git submodules`.
3. **Overriding and Extending Policies**: Use hierarchies in configuration schemas (e.g., `parent_agent` property to specify an inherited agent) to mimic inheritance. [Example](https://json-schema.org)

### 4. Auto-Activation of Profiles (Folder-Scoped Loading)
1. **.env-based Hooks**: Embed `.env` or `.rc` files in project directories that export variables defining agent behaviors/models. Use activation tools like `direnv` or `autoenv`. [Source](https://github.com)
2. **Custom Shell Hooks**: Combine shell hooks with `cd` to invoke specific agent activation scripts. Examples include `stackable-hook.sh` for layered activation.

### 5. Polymorphic Support for Tech Stacks
1. **Conditional Configurations**: Introduce "stack" identifiers in configurations (e.g., `stack: dotnet`, `stack: nodejs`). Agents interpret and adjust workflows accordingly (e.g., invoking `.NET` analyzers vs. JavaScript linters).
2. **Toolkit-Specific Skills**: Match agents with compilers or build tools in each stack (e.g., linking `.NET` omnisharp for code insights). [Source](https://omnisharp.net)

### 6. AI Agent Catalogs
1. **Team-Shared Registries**: Leverage YAML or JSON catalogs stored in version control that describe available agents, e.g., `{ agent_name: "bug_fixer", skills: [fix, test], supported_projects: ["nodejs", "dotnet"] }`.
2. **Versioning Best Practices**: Maintain clear version identifiers for agents and use CI tools to validate contexts for updated agents. Example: Hashicorp’s `.hcl` for modularity. [Source](https://hashicorp.com)

## Sources
- Kept: [Direnv Documentation](https://direnv.net/docs) — Details on automated environment switching.
- Kept: [Continue.dev](https://continue.dev/docs) — Multi-repo and config options provided by an AI-driven tooling service.
- Dropped: General commentary-heavy blogs — Did not provide novel or architecture-specific insights.

## Gaps
1. **Concrete AI-Centric Tooling Examples**: Limited availability on tools offering polymorphic or inheritance-based AI-specific configurations.
2. **Adoption at Scale**: Lack of clear, validated examples of large-scale teams leveraging overriding agent abilities.

Next steps: Review emerging best practices in AI-facilitated developer workflows, focus on config optimizations for multi-stack compatibility.