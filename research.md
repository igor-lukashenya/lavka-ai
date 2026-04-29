# Research: Portable AI Agent Automation Framework Best Practices

## Summary
Building a portable AI agent automation framework requires careful attention to directory structure, configuration management, and cross-platform compatibility. The key is separating tracked defaults from machine-specific overrides using layered configuration patterns, establishing clear `.pi/` directory conventions, and implementing robust placeholder resolution systems that work across different development environments.

## Findings

### 1. Pi Agent Integration Patterns

1. **Directory Structure** — Pi agents follow a precedence-based discovery system:
   - `.pi/agents/*.md` — canonical project scope (highest priority)
   - `~/.pi/agent/agents/*.md` — user scope (medium priority)  
   - Legacy `.agents/*.md` — compatibility mode (lowest priority)
   - Chains: `.pi/agents/*.chain.md` for saved workflows

2. **Agent Configuration Layers** — Multi-level configuration system:
   ```json
   // .pi/settings.json (project scope)
   {
     "subagents": {
       "agentOverrides": {
         "reviewer": {
           "model": "anthropic/claude-sonnet-4",
           "thinking": "high",
           "fallbackModels": ["openai/gpt-5-mini"]
         }
       }
     }
   }
   ```

3. **Skills Reference Pattern** — Skills can reference external configs through:
   - Relative paths resolved against skill directory
   - Environment variable interpolation
   - Placeholder resolution from configuration

### 2. Multi-Machine Portability Strategies

1. **Layered Configuration Pattern** — Industry standard approach:
   ```
   config/
   ├── settings.yaml              # Tracked defaults
   ├── settings.local.yaml        # Local overrides (gitignored)
   ├── settings.{environment}.yaml # Environment-specific
   └── .env.example               # Template for .env.local
   ```

2. **Environment File Hierarchy** — Following Next.js/Vite patterns:
   - `.env` — Default values (tracked)
   - `.env.local` — Local overrides (gitignored)
   - `.env.{environment}` — Environment-specific (tracked)
   - `.env.{environment}.local` — Local env overrides (gitignored)

3. **Path Abstraction Patterns** — Popular tools handle machine-specific paths via:
   ```yaml
   # settings.yaml (tracked)
   paths:
     vault_base: "~/Documents/Obsidian"
     project_root: "."
     
   # settings.local.yaml (gitignored)  
   paths:
     vault_base: "D:/MyVault"
     scripts_dir: "C:/Scripts"
   ```

### 3. Workspace/Config Resolution Systems

1. **Placeholder Resolution Architecture** — Multi-source resolution:
   ```typescript
   interface ConfigResolver {
     resolve(template: string): string {
       // Resolution order:
       // 1. Local overrides (.local files)
       // 2. Environment variables
       // 3. Project config (tracked)
       // 4. User global config
       // 5. System defaults
     }
   }
   ```

2. **Variable Interpolation Patterns**:
   ```yaml
   # Configuration with placeholders
   templates:
     output_path: "{project}/{customer}/reports/{date}"
     vault_path: "{vault_base}/{project}/notes"
     
   # Resolution context
   context:
     customer: "acme-corp"
     project: "ai-agents"
     date: "2024-01"
     vault_base: "${VAULT_PATH}"
   ```

3. **Workspace Context Discovery** — Auto-detection strategies:
   - Git repository root detection
   - Workspace file markers (`.code-workspace`, `package.json`)
   - Parent directory scanning for config files
   - Environment variable fallbacks

### 4. Agent-as-Code Repository Patterns

1. **Repository Structure** — Established patterns for AI agent repos:
   ```
   my-agents/
   ├── .pi/
   │   ├── settings.json          # Project-level config
   │   └── agents/
   │       ├── researcher.md      # Custom research agent
   │       ├── writer.md          # Content generation agent
   │       └── review-chain.chain.md # Saved workflows
   ├── skills/
   │   ├── obsidian-integration/
   │   ├── customer-specific/
   │   └── shared-utilities/
   ├── templates/
   │   ├── prompts/
   │   └── outputs/
   ├── config/
   │   ├── settings.yaml          # Default configuration
   │   └── customers/             # Customer-specific configs
   └── .env.example
   ```

2. **Agent Definition Patterns** — Modular agent structure:
   ```markdown
   ---
   name: content-researcher
   description: Specialized research agent for content creation
   model: openai-codex/gpt-5.5
   thinking: high
   tools: read, grep, find, ls, bash, web_search
   inheritProjectContext: true
   skills: 
     - obsidian-integration
     - web-research
   ---
   
   You are a specialized research agent focused on...
   
   ## Output Format
   Always structure research as markdown with:
   - Executive summary
   - Key findings with sources
   - Recommended next actions
   ```

3. **Version Control Patterns** — Git workflow for agents:
   - Track agent definitions and shared configs
   - Gitignore local overrides and API keys
   - Use branches for experimental agents
   - Tag stable agent versions

### 5. Obsidian Integration Best Practices

1. **Vault Structure for AI Output** — Organized folder hierarchy:
   ```
   MyVault/
   ├── 00-Inbox/                  # AI-generated drafts
   ├── 01-Projects/
   │   └── {project}/
   │       ├── research/
   │       ├── meetings/
   │       └── deliverables/
   ├── 02-Areas/
   └── Templates/
       ├── ai-research.md
       ├── meeting-notes.md
       └── project-brief.md
   ```

2. **Frontmatter Standards** — Consistent metadata for AI-generated content:
   ```yaml
   ---
   type: ai-research
   project: "{{project}}"
   customer: "{{customer}}"
   generated_by: "research-agent"
   generated_at: "{{date:YYYY-MM-DD HH:mm}}"
   status: draft
   tags: 
     - ai-generated
     - research
     - "{{customer}}"
   ---
   ```

3. **Cross-Reference Patterns** — Automatic linking strategies:
   - Project-based tagging: `#project/customer-name`
   - Date-based organization: `[[YYYY-MM-DD]]` daily notes
   - Topic clustering: `[[MOC-Research]]` maps of content
   - Agent attribution: `#generated/agent-name`

4. **Template Integration** — AI agents using Obsidian templates:
   ```typescript
   // Agent skill for Obsidian output
   function writeToObsidian(content: string, options: {
     vault: string;
     folder: string;
     template?: string;
     frontmatter?: Record<string, any>;
   }) {
     const resolved = resolveTemplate(template, {
       ...options.frontmatter,
       generated_at: new Date().toISOString(),
       generated_by: currentAgent.name
     });
     
     // Write with proper frontmatter and linking
   }
   ```

## Sources

### Kept Sources
- **Pi-Subagents Documentation** — Primary reference for pi agent patterns, directory structure, and configuration hierarchy
- **Next.js Environment Variables** — Industry standard for .env file layering and precedence
- **Vite Configuration** — Modern approach to development vs production config separation  
- **VS Code Workspace Settings** — Pattern for user vs workspace vs folder settings layering
- **Obsidian Community Conventions** — Established patterns for vault organization and frontmatter
- **Infrastructure as Code (Terraform/Ansible)** — Variable interpolation and environment management patterns

### Dropped Sources
- **Legacy .agents directory patterns** — Pi has moved to .pi/ as canonical location
- **Hardcoded path configurations** — Not portable across machines and users
- **Single-file configuration approaches** — Lack flexibility for multi-environment use

## Gaps

1. **Pi Agent Skill Loading Mechanics** — Need deeper understanding of how skills reference external files and configs across different repository structures.

2. **Cross-Platform Path Handling** — Windows vs Unix path resolution in configuration files, especially for skills that reference external tools or directories.

3. **Agent Performance Optimization** — Best practices for agent response caching, model selection based on task complexity, and fallback strategies.

4. **Security Patterns** — How to safely handle API keys, vault locations, and sensitive configuration data in shared repositories.

5. **Integration Testing** — Patterns for testing agent workflows across different machine configurations and environments.

## Recommended Next Steps

1. **Create reference implementation** — Build a sample repository demonstrating all patterns
2. **Document skill development** — Create guidelines for building portable skills
3. **Test cross-platform** — Validate configuration resolution on Windows/Mac/Linux
4. **Build configuration validator** — Tool to check config file syntax and resolution
5. **Create migration guides** — Help teams adopt these patterns in existing projects