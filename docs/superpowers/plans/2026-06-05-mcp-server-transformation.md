# CR3W MCP Server Transformation - Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform the CR3W Pi package into an MCP-first server that serves skills, agents, workflows, and project context to any MCP-compatible AI tool.

**Architecture:** A Node.js stdio MCP server built with `@modelcontextprotocol/sdk`. It reads existing markdown content (skills, agents, chains) from disk and serves them as MCP resources. Tools provide dynamic actions (resolve config, run doctor, onboard projects). Prompts expose workflow triggers.

**Tech Stack:** TypeScript, `@modelcontextprotocol/sdk`, tsup (bundler), Node.js stdio transport

---

## File Structure

```
cr3w/
├── src/
│   ├── index.ts                 # MCP server entry point (stdio transport, registers all capabilities)
│   ├── tools/
│   │   ├── workflow.ts          # get_workflow, get_agent_instructions, list_available
│   │   ├── context.ts          # resolve_project_context, resolve_machine_config
│   │   ├── onboard.ts          # onboard_project, finalize_onboard
│   │   ├── doctor.ts           # health check tool
│   │   └── instructions.ts     # generate_instructions tool
│   ├── resources/
│   │   ├── skills.ts           # Resource provider for skills/*.md
│   │   ├── agents.ts           # Resource provider for agents/*.md
│   │   └── workflows.ts        # Resource provider for chains/*.md
│   ├── prompts/
│   │   └── index.ts            # MCP prompt definitions (implement, ticket, weekly-report, etc.)
│   └── lib/
│       ├── config.ts           # Config loading (machine + project), env var overrides
│       ├── content.ts          # Markdown file reading utilities (frontmatter parsing, directory scanning)
│       └── paths.ts            # Path resolution (package root, project root, machine config path)
├── skills/                      # UNCHANGED
├── agents/                      # UNCHANGED
├── chains/                      # UNCHANGED
├── prompts/                     # UNCHANGED (read by MCP prompts layer)
├── templates/                   # UNCHANGED
├── legacy/
│   └── extensions/cr3w/index.ts # Archived Pi extension
├── dist/                        # Build output (gitignored)
├── package.json                 # Updated: bin entry, new deps, build scripts
├── tsconfig.json                # TypeScript config for the MCP server
├── tsup.config.ts               # Bundler config
└── .gitignore                   # Add dist/
```

---

### Task 1: Project Setup - Move Pi Extension to Legacy and Initialize MCP Package

**Files:**

- Move: `extensions/cr3w/index.ts` -> `legacy/extensions/cr3w/index.ts`
- Modify: `package.json`
- Create: `tsconfig.json`
- Create: `tsup.config.ts`
- Modify: `.gitignore`

- [ ] **Step 1: Move the Pi extension to legacy**

```bash
mkdir -p legacy/extensions/cr3w
mv extensions/cr3w/index.ts legacy/extensions/cr3w/index.ts
rmdir extensions/cr3w
rmdir extensions
```

- [ ] **Step 2: Update package.json**

Replace the entire `package.json` with:

```json
{
  "name": "@cr3w/mcp-server",
  "version": "2.0.0",
  "description": "CR3W MCP server - development toolkit providing skills, workflows, and project context to AI tools",
  "type": "module",
  "bin": {
    "cr3w-mcp": "./dist/index.js"
  },
  "main": "./dist/index.js",
  "scripts": {
    "build": "tsup",
    "dev": "tsup --watch",
    "start": "node dist/index.js",
    "lint": "markdownlint-cli2 \"**/*.md\" \"#node_modules\" \"#legacy\" \"#docs/archive\" \"#.pi\" \"#dist\"",
    "lint:fix": "markdownlint-cli2 --fix \"**/*.md\" \"#node_modules\" \"#legacy\" \"#docs/archive\" \"#.pi\" \"#dist\"",
    "prepublishOnly": "npm run build"
  },
  "keywords": [
    "mcp",
    "mcp-server",
    "cr3w",
    "ai-toolkit",
    "copilot",
    "claude"
  ],
  "license": "MIT",
  "dependencies": {
    "@modelcontextprotocol/sdk": "^1.12.0"
  },
  "devDependencies": {
    "@types/node": "^22.0.0",
    "markdownlint-cli2": "^0.18.1",
    "tsup": "^8.4.0",
    "typescript": "^5.7.0"
  },
  "engines": {
    "node": ">=18.0.0"
  },
  "files": [
    "dist",
    "skills",
    "agents",
    "chains",
    "prompts",
    "templates"
  ]
}
```

- [ ] **Step 3: Create tsconfig.json**

```json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "lib": ["ES2022"],
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": false,
    "sourceMap": true
  },
  "include": ["src/**/*.ts"],
  "exclude": ["node_modules", "dist", "legacy"]
}
```

- [ ] **Step 4: Create tsup.config.ts**

```typescript
import { defineConfig } from "tsup";

export default defineConfig({
  entry: ["src/index.ts"],
  format: ["esm"],
  target: "node18",
  outDir: "dist",
  clean: true,
  sourcemap: true,
  banner: {
    js: "#!/usr/bin/env node",
  },
});
```

- [ ] **Step 5: Update .gitignore**

Add these lines to the existing `.gitignore`:

```
dist/
```

- [ ] **Step 6: Install dependencies**

```bash
rm -rf node_modules package-lock.json
npm install
```

Run: `npm install`
Expected: Clean install with `@modelcontextprotocol/sdk`, `tsup`, `typescript`, `@types/node`

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "feat: initialize MCP server project structure

- Move Pi extension to legacy/
- Update package.json for MCP server (bin entry, new deps)
- Add tsconfig.json and tsup.config.ts
- Add dist/ to .gitignore"
```

---

### Task 2: Core Library - Path Resolution and Content Utilities

**Files:**

- Create: `src/lib/paths.ts`
- Create: `src/lib/content.ts`
- Create: `src/lib/config.ts`

- [ ] **Step 1: Create src/lib/paths.ts**

This module resolves all paths the server needs. The package root is the directory containing `package.json` (two levels up from `dist/index.js` at runtime, or found via `import.meta.url` in dev).

```typescript
import { dirname, resolve, join } from "node:path";
import { fileURLToPath } from "node:url";
import { existsSync } from "node:fs";
import { homedir } from "node:os";

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

function findPackageRoot(): string {
  let dir = __dirname;
  for (let i = 0; i < 5; i++) {
    if (existsSync(join(dir, "package.json")) && existsSync(join(dir, "skills"))) {
      return dir;
    }
    dir = dirname(dir);
  }
  // Fallback: assume two levels up from dist/
  return resolve(__dirname, "..", "..");
}

export const PACKAGE_ROOT = findPackageRoot();
export const SKILLS_DIR = join(PACKAGE_ROOT, "skills");
export const AGENTS_DIR = join(PACKAGE_ROOT, "agents");
export const CHAINS_DIR = join(PACKAGE_ROOT, "chains");
export const PROMPTS_DIR = join(PACKAGE_ROOT, "prompts");
export const TEMPLATES_DIR = join(PACKAGE_ROOT, "templates");

export const MACHINE_CONFIG_PATH = join(homedir(), ".cr3w", "config.json");

export function findProjectRoot(startPath?: string): string | null {
  let dir = startPath || process.cwd();
  for (let i = 0; i < 20; i++) {
    if (existsSync(join(dir, ".cr3w"))) {
      return dir;
    }
    const parent = dirname(dir);
    if (parent === dir) break;
    dir = parent;
  }
  return null;
}
```

- [ ] **Step 2: Create src/lib/content.ts**

Utilities for reading and listing markdown content files with frontmatter parsing.

```typescript
import { readFileSync, readdirSync, existsSync } from "node:fs";
import { join, basename, extname } from "node:path";

export interface ContentItem {
  name: string;
  description: string;
  filePath: string;
}

export interface ContentWithBody extends ContentItem {
  body: string;
}

export function parseFrontmatter(raw: string): { meta: Record<string, string>; body: string } {
  const match = raw.match(/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/);
  if (!match) {
    return { meta: {}, body: raw };
  }
  const meta: Record<string, string> = {};
  for (const line of match[1].split("\n")) {
    const colonIdx = line.indexOf(":");
    if (colonIdx > 0) {
      const key = line.slice(0, colonIdx).trim();
      const value = line.slice(colonIdx + 1).trim().replace(/^["']|["']$/g, "");
      meta[key] = value;
    }
  }
  return { meta, body: match[2] };
}

export function listSkills(skillsDir: string): ContentItem[] {
  if (!existsSync(skillsDir)) return [];
  const items: ContentItem[] = [];
  for (const entry of readdirSync(skillsDir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const skillFile = join(skillsDir, entry.name, "SKILL.md");
    if (!existsSync(skillFile)) continue;
    const raw = readFileSync(skillFile, "utf-8");
    const { meta } = parseFrontmatter(raw);
    items.push({
      name: meta.name || entry.name,
      description: meta.description || "",
      filePath: skillFile,
    });
  }
  return items;
}

export function listAgents(agentsDir: string): ContentItem[] {
  if (!existsSync(agentsDir)) return [];
  const items: ContentItem[] = [];
  for (const entry of readdirSync(agentsDir)) {
    if (!entry.endsWith(".md")) continue;
    const filePath = join(agentsDir, entry);
    const raw = readFileSync(filePath, "utf-8");
    const { meta } = parseFrontmatter(raw);
    const name = basename(entry, ".md").replace(/^cr3w-/, "");
    items.push({
      name,
      description: meta.description || "",
      filePath,
    });
  }
  return items;
}

export function listChains(chainsDir: string): ContentItem[] {
  if (!existsSync(chainsDir)) return [];
  const items: ContentItem[] = [];
  for (const entry of readdirSync(chainsDir)) {
    if (!entry.endsWith(".chain.md")) continue;
    const filePath = join(chainsDir, entry);
    const raw = readFileSync(filePath, "utf-8");
    const { meta } = parseFrontmatter(raw);
    const name = basename(entry, ".chain.md");
    items.push({
      name,
      description: meta.description || "",
      filePath,
    });
  }
  return items;
}

export function readContent(filePath: string): ContentWithBody | null {
  if (!existsSync(filePath)) return null;
  const raw = readFileSync(filePath, "utf-8");
  const { meta, body } = parseFrontmatter(raw);
  return {
    name: meta.name || basename(filePath, extname(filePath)),
    description: meta.description || "",
    filePath,
    body: raw,
  };
}

export function readSkillContent(skillsDir: string, name: string): string | null {
  const skillFile = join(skillsDir, name, "SKILL.md");
  if (!existsSync(skillFile)) return null;
  return readFileSync(skillFile, "utf-8");
}
```

- [ ] **Step 3: Create src/lib/config.ts**

Configuration loading with env var overrides.

```typescript
import { existsSync, readFileSync, mkdirSync, writeFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { MACHINE_CONFIG_PATH } from "./paths.js";

export interface MachineConfig {
  obsidianVault?: string;
  gitAuthor?: string;
  projects?: Record<string, string>;
}

export interface ProjectConfig {
  project?: string;
  description?: string;
  customer?: string;
  stack?: {
    backend?: string;
    frontend?: string;
    testing?: string;
  };
  repos?: Array<{ name: string; path: string; tech?: string[]; type?: string }>;
  conventions?: Record<string, string>;
  task_management?: { tool: string; project_key?: string; base_url?: string };
  destinations?: Record<string, unknown>;
}

export function loadMachineConfig(): MachineConfig {
  const config: MachineConfig = {};

  // Load from config file
  if (existsSync(MACHINE_CONFIG_PATH)) {
    try {
      const raw = readFileSync(MACHINE_CONFIG_PATH, "utf-8");
      const parsed = JSON.parse(raw);
      Object.assign(config, parsed);
    } catch {
      // Invalid JSON - return defaults
    }
  }

  // Env var overrides
  if (process.env.CR3W_OBSIDIAN_VAULT) {
    config.obsidianVault = process.env.CR3W_OBSIDIAN_VAULT;
  }
  if (process.env.CR3W_GIT_AUTHOR) {
    config.gitAuthor = process.env.CR3W_GIT_AUTHOR;
  }

  return config;
}

export function loadProjectConfig(projectRoot: string): ProjectConfig | null {
  const workspacePath = join(projectRoot, ".cr3w", "workspace.yaml");
  if (!existsSync(workspacePath)) return null;

  const raw = readFileSync(workspacePath, "utf-8");
  // Simple YAML parsing for the flat structure we use
  return parseSimpleYaml(raw);
}

export function loadProjectContext(projectRoot: string): string | null {
  const contextPath = join(projectRoot, ".cr3w", "context.md");
  if (!existsSync(contextPath)) return null;
  return readFileSync(contextPath, "utf-8");
}

export function ensureMachineConfig(): { created: boolean; path: string } {
  if (existsSync(MACHINE_CONFIG_PATH)) {
    return { created: false, path: MACHINE_CONFIG_PATH };
  }
  const dir = dirname(MACHINE_CONFIG_PATH);
  mkdirSync(dir, { recursive: true });
  const defaults: MachineConfig = {
    gitAuthor: "",
    projects: {},
  };
  writeFileSync(MACHINE_CONFIG_PATH, JSON.stringify(defaults, null, 2), "utf-8");
  return { created: true, path: MACHINE_CONFIG_PATH };
}

function parseSimpleYaml(raw: string): Record<string, any> {
  const result: Record<string, any> = {};
  const lines = raw.split("\n");
  let currentKey = "";
  let currentArray: any[] | null = null;

  for (const line of lines) {
    // Skip comments and empty lines
    if (line.trim().startsWith("#") || line.trim() === "") continue;

    // Top-level key
    const topMatch = line.match(/^(\w[\w_]*)\s*:\s*(.*)$/);
    if (topMatch) {
      if (currentArray && currentKey) {
        result[currentKey] = currentArray;
      }
      currentArray = null;
      const [, key, value] = topMatch;
      const cleanValue = value.replace(/^["']|["']$/g, "").trim();
      if (cleanValue) {
        result[key] = cleanValue;
      }
      currentKey = key;
      continue;
    }

    // Nested key (2 spaces)
    const nestedMatch = line.match(/^  (\w[\w_]*)\s*:\s*(.*)$/);
    if (nestedMatch && currentKey) {
      if (typeof result[currentKey] !== "object" || Array.isArray(result[currentKey])) {
        result[currentKey] = {};
      }
      const [, key, value] = nestedMatch;
      result[currentKey][key] = value.replace(/^["']|["']$/g, "").trim();
      continue;
    }

    // Array item
    const arrayMatch = line.match(/^\s*-\s+(.+)$/);
    if (arrayMatch && currentKey) {
      if (!currentArray) currentArray = [];
      currentArray.push(arrayMatch[1].trim());
    }
  }

  if (currentArray && currentKey) {
    result[currentKey] = currentArray;
  }

  return result;
}
```

- [ ] **Step 4: Verify the files compile**

```bash
npx tsc --noEmit
```

Expected: No errors (might have errors for missing `src/index.ts` - that's expected at this point)

- [ ] **Step 5: Commit**

```bash
git add src/lib/
git commit -m "feat: add core library - paths, content, and config modules

- paths.ts: resolves package root, skills/agents/chains dirs, machine config
- content.ts: reads and lists markdown files with frontmatter parsing
- config.ts: loads machine + project config with env var overrides"
```

---

### Task 3: MCP Server Entry Point

**Files:**

- Create: `src/index.ts`

- [ ] **Step 1: Create src/index.ts**

The entry point creates the MCP server, registers all tools/resources/prompts, and starts the stdio transport.

```typescript
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { registerWorkflowTools } from "./tools/workflow.js";
import { registerContextTools } from "./tools/context.js";
import { registerOnboardTools } from "./tools/onboard.js";
import { registerDoctorTool } from "./tools/doctor.js";
import { registerInstructionsTool } from "./tools/instructions.js";
import { registerSkillResources } from "./resources/skills.js";
import { registerAgentResources } from "./resources/agents.js";
import { registerWorkflowResources } from "./resources/workflows.js";
import { registerPrompts } from "./prompts/index.js";

const server = new McpServer({
  name: "cr3w",
  version: "2.0.0",
});

// Register tools
registerWorkflowTools(server);
registerContextTools(server);
registerOnboardTools(server);
registerDoctorTool(server);
registerInstructionsTool(server);

// Register resources
registerSkillResources(server);
registerAgentResources(server);
registerWorkflowResources(server);

// Register prompts
registerPrompts(server);

// Start stdio transport
const transport = new StdioServerTransport();
await server.connect(transport);
```

- [ ] **Step 2: Build to verify structure compiles**

```bash
npm run build
```

Expected: Fails because tool/resource/prompt modules don't exist yet. That's fine - we just want `src/index.ts` committed.

- [ ] **Step 3: Commit**

```bash
git add src/index.ts
git commit -m "feat: add MCP server entry point

Registers all tools, resources, and prompts, starts stdio transport."
```

---

### Task 4: Workflow Tools (get_workflow, get_agent_instructions, list_available)

**Files:**

- Create: `src/tools/workflow.ts`

- [ ] **Step 1: Create src/tools/workflow.ts**

```typescript
import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { readFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import {
  listSkills,
  listAgents,
  listChains,
  readContent,
  parseFrontmatter,
} from "../lib/content.js";
import { SKILLS_DIR, AGENTS_DIR, CHAINS_DIR } from "../lib/paths.js";

export function registerWorkflowTools(server: McpServer): void {
  server.tool(
    "get_workflow",
    "Get a workflow/chain definition with step-by-step instructions. Returns the chain steps, each referencing an agent with its role and instructions.",
    { name: z.string().describe("Workflow name (e.g. 'feature-implementation', 'bug-fix', 'weekly-report')") },
    async ({ name }) => {
      // Try exact match first, then with common variations
      const candidates = [
        join(CHAINS_DIR, `${name}.chain.md`),
        join(CHAINS_DIR, `${name.replace(/^cr3w-/, "")}.chain.md`),
      ];

      let chainPath: string | null = null;
      for (const candidate of candidates) {
        if (existsSync(candidate)) {
          chainPath = candidate;
          break;
        }
      }

      if (!chainPath) {
        const available = listChains(CHAINS_DIR).map((c) => c.name);
        return {
          content: [
            {
              type: "text",
              text: `Workflow "${name}" not found. Available workflows:\n${available.map((n) => `- ${n}`).join("\n")}`,
            },
          ],
        };
      }

      const raw = readFileSync(chainPath, "utf-8");
      const { meta, body } = parseFrontmatter(raw);

      // Parse chain steps (## agent-name sections)
      const steps = parseChainSteps(body);

      // For each step, try to load the agent instructions
      const enrichedSteps = steps.map((step, idx) => {
        const agentFile = join(AGENTS_DIR, `cr3w-${step.agent}.md`);
        let agentInstructions = "";
        if (existsSync(agentFile)) {
          agentInstructions = readFileSync(agentFile, "utf-8");
        }
        return {
          step: idx + 1,
          agent: step.agent,
          instructions: step.instructions,
          options: step.options,
          agentInstructions: agentInstructions
            ? `\n--- Agent instructions for ${step.agent} ---\n${agentInstructions}`
            : "(agent file not found)",
        };
      });

      const result = {
        name: meta.name || name,
        description: meta.description || "",
        steps: enrichedSteps,
      };

      return {
        content: [{ type: "text", text: JSON.stringify(result, null, 2) }],
      };
    }
  );

  server.tool(
    "get_agent_instructions",
    "Get the full instruction set for a specific agent role. Returns the complete markdown content.",
    { name: z.string().describe("Agent name (e.g. 'reporter', 'feature-planner', 'api-worker')") },
    async ({ name }) => {
      const candidates = [
        join(AGENTS_DIR, `cr3w-${name}.md`),
        join(AGENTS_DIR, `${name}.md`),
      ];

      for (const candidate of candidates) {
        if (existsSync(candidate)) {
          const content = readFileSync(candidate, "utf-8");
          return { content: [{ type: "text", text: content }] };
        }
      }

      const available = listAgents(AGENTS_DIR).map((a) => a.name);
      return {
        content: [
          {
            type: "text",
            text: `Agent "${name}" not found. Available agents:\n${available.map((n) => `- ${n}`).join("\n")}`,
          },
        ],
      };
    }
  );

  server.tool(
    "list_available",
    "List all available skills, workflows, or agents with their names and descriptions.",
    { type: z.enum(["skills", "workflows", "agents"]).describe("What to list") },
    async ({ type }) => {
      let items;
      switch (type) {
        case "skills":
          items = listSkills(SKILLS_DIR);
          break;
        case "workflows":
          items = listChains(CHAINS_DIR);
          break;
        case "agents":
          items = listAgents(AGENTS_DIR);
          break;
      }
      const listing = items.map((i) => `- **${i.name}**: ${i.description}`).join("\n");
      return {
        content: [{ type: "text", text: `Available ${type}:\n\n${listing}` }],
      };
    }
  );
}

interface ChainStep {
  agent: string;
  instructions: string;
  options: Record<string, string>;
}

function parseChainSteps(body: string): ChainStep[] {
  const steps: ChainStep[] = [];
  const sections = body.split(/^## /m).filter((s) => s.trim());

  for (const section of sections) {
    const lines = section.split("\n");
    const agentLine = lines[0].trim();
    // Agent name is the first line (the heading text after ##)
    const agent = agentLine.replace(/^cr3w-/, "");

    const options: Record<string, string> = {};
    const instructionLines: string[] = [];

    for (let i = 1; i < lines.length; i++) {
      const line = lines[i];
      // Lines like "key: value" before any prose are options
      const optMatch = line.match(/^(\w+)\s*:\s*(.+)$/);
      if (optMatch && instructionLines.length === 0) {
        options[optMatch[1]] = optMatch[2].trim();
      } else {
        instructionLines.push(line);
      }
    }

    steps.push({
      agent,
      instructions: instructionLines.join("\n").trim(),
      options,
    });
  }

  return steps;
}
```

- [ ] **Step 2: Verify types**

```bash
npx tsc --noEmit src/tools/workflow.ts
```

Note: This will show errors for missing `zod` - we need to add it. The MCP SDK re-exports zod, but let's add it as a dependency to be safe.

- [ ] **Step 3: Add zod dependency**

```bash
npm install zod
```

- [ ] **Step 4: Commit**

```bash
git add src/tools/workflow.ts package.json package-lock.json
git commit -m "feat: add workflow tools (get_workflow, get_agent_instructions, list_available)

- get_workflow: returns chain definition with enriched agent instructions
- get_agent_instructions: returns full agent markdown
- list_available: lists skills, workflows, or agents with descriptions"
```

---

### Task 5: Context Tools (resolve_project_context, resolve_machine_config)

**Files:**

- Create: `src/tools/context.ts`

- [ ] **Step 1: Create src/tools/context.ts**

```typescript
import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { loadMachineConfig, loadProjectConfig, loadProjectContext, ensureMachineConfig } from "../lib/config.js";
import { findProjectRoot, PACKAGE_ROOT, MACHINE_CONFIG_PATH } from "../lib/paths.js";

export function registerContextTools(server: McpServer): void {
  server.tool(
    "resolve_project_context",
    "Get the current project's configuration including tech stack, repos, domain knowledge, and conventions. Searches up from the given path for a .cr3w/ directory.",
    { path: z.string().optional().describe("Path to start searching from (defaults to server CWD)") },
    async ({ path }) => {
      const startPath = path || process.cwd();
      const projectRoot = findProjectRoot(startPath);

      if (!projectRoot) {
        return {
          content: [
            {
              type: "text",
              text: `No .cr3w/ configuration found searching up from "${startPath}". Run onboard_project to set up this project.`,
            },
          ],
        };
      }

      const projectConfig = loadProjectConfig(projectRoot);
      const contextMd = loadProjectContext(projectRoot);
      const machineConfig = loadMachineConfig();

      const result = {
        projectRoot,
        config: projectConfig,
        context: contextMd,
        machine: {
          gitAuthor: machineConfig.gitAuthor,
          obsidianVault: machineConfig.obsidianVault,
        },
        cr3wPackageRoot: PACKAGE_ROOT,
      };

      return {
        content: [{ type: "text", text: JSON.stringify(result, null, 2) }],
      };
    }
  );

  server.tool(
    "resolve_machine_config",
    "Get machine-level CR3W settings (Obsidian vault path, git author, registered projects). Settings come from ~/.cr3w/config.json with environment variable overrides.",
    {},
    async () => {
      const { created, path: configPath } = ensureMachineConfig();
      const config = loadMachineConfig();

      const result = {
        configPath,
        created,
        ...config,
        _note: created
          ? "Config file was just created with defaults. Please edit it to set your gitAuthor and project paths."
          : undefined,
      };

      return {
        content: [{ type: "text", text: JSON.stringify(result, null, 2) }],
      };
    }
  );
}
```

- [ ] **Step 2: Commit**

```bash
git add src/tools/context.ts
git commit -m "feat: add context tools (resolve_project_context, resolve_machine_config)

- resolve_project_context: finds .cr3w/ config, loads workspace + context + machine settings
- resolve_machine_config: returns machine-level settings, creates defaults if missing"
```

---

### Task 6: Onboard Tools (onboard_project, finalize_onboard)

**Files:**

- Create: `src/tools/onboard.ts`

- [ ] **Step 1: Create src/tools/onboard.ts**

```typescript
import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { existsSync, readdirSync, mkdirSync, writeFileSync, readFileSync } from "node:fs";
import { join, basename } from "node:path";
import { TEMPLATES_DIR } from "../lib/paths.js";

interface DetectedStack {
  backend?: string;
  frontend?: string;
  testing?: string;
  repos: Array<{ name: string; path: string; tech: string[]; type: string }>;
}

export function registerOnboardTools(server: McpServer): void {
  server.tool(
    "onboard_project",
    "Scan a project directory to detect its tech stack and structure. Returns detected info. If interactive is false, auto-generates .cr3w/ config with defaults. If interactive is true (default), returns questions for the AI to ask the user before calling finalize_onboard.",
    {
      path: z.string().describe("Path to the project root directory to scan"),
      interactive: z.boolean().optional().describe("If true (default), return questions instead of auto-generating. If false, write config with detected defaults."),
    },
    async ({ path, interactive = true }) => {
      if (!existsSync(path)) {
        return {
          content: [{ type: "text", text: `Path "${path}" does not exist.` }],
        };
      }

      const detected = scanProjectDirectory(path);
      const projectName = basename(path);

      if (!interactive) {
        // Auto-generate config
        const cr3wDir = join(path, ".cr3w");
        mkdirSync(cr3wDir, { recursive: true });

        const workspace = generateWorkspaceYaml(projectName, detected);
        writeFileSync(join(cr3wDir, "workspace.yaml"), workspace, "utf-8");

        const context = `# ${projectName}\n\n## Architecture\n\nTODO: Describe the project architecture and domain knowledge here.\n`;
        writeFileSync(join(cr3wDir, "context.md"), context, "utf-8");

        return {
          content: [
            {
              type: "text",
              text: JSON.stringify(
                {
                  status: "created",
                  files: [join(cr3wDir, "workspace.yaml"), join(cr3wDir, "context.md")],
                  detected,
                  note: "Config generated with detected defaults. Edit .cr3w/workspace.yaml and .cr3w/context.md to refine.",
                },
                null,
                2
              ),
            },
          ],
        };
      }

      // Interactive: return detected info + questions
      const questions = [
        { id: "name", question: `Confirm project name`, detected: projectName, type: "confirm" },
        { id: "description", question: "Short project description", type: "freeform" },
      ];

      if (detected.backend) {
        questions.push({
          id: "backend",
          question: `Detected backend: ${detected.backend}. Correct?`,
          detected: detected.backend,
          type: "confirm",
        });
      }

      if (detected.frontend) {
        questions.push({
          id: "frontend",
          question: `Detected frontend: ${detected.frontend}. Correct?`,
          detected: detected.frontend,
          type: "confirm",
        });
      }

      questions.push({
        id: "conventions",
        question: "Any special conventions to document? (branching strategy, commit format, etc.)",
        type: "freeform",
      } as any);

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              {
                status: "interactive",
                detected,
                suggestedName: projectName,
                questions,
                instruction: "Ask the user each question, then call finalize_onboard with the collected answers.",
              },
              null,
              2
            ),
          },
        ],
      };
    }
  );

  server.tool(
    "finalize_onboard",
    "Write .cr3w/ configuration files after collecting user answers from onboard_project interactive mode.",
    {
      path: z.string().describe("Path to the project root directory"),
      name: z.string().describe("Project name"),
      description: z.string().optional().describe("Short project description"),
      stack: z
        .object({
          backend: z.string().optional(),
          frontend: z.string().optional(),
          testing: z.string().optional(),
        })
        .optional()
        .describe("Tech stack"),
      conventions: z.string().optional().describe("Project conventions to document"),
      context: z.string().optional().describe("Additional domain context for context.md"),
    },
    async ({ path, name, description, stack, conventions, context }) => {
      const cr3wDir = join(path, ".cr3w");
      mkdirSync(cr3wDir, { recursive: true });

      // Re-scan for repo detection
      const detected = scanProjectDirectory(path);

      // Generate workspace.yaml
      const workspace = generateWorkspaceYaml(name, detected, {
        description,
        stack,
        conventions,
      });
      writeFileSync(join(cr3wDir, "workspace.yaml"), workspace, "utf-8");

      // Generate context.md
      const contextContent = [
        `# ${name}`,
        "",
        description ? `${description}` : "",
        "",
        "## Architecture",
        "",
        stack?.backend ? `- **Backend**: ${stack.backend}` : "",
        stack?.frontend ? `- **Frontend**: ${stack.frontend}` : "",
        stack?.testing ? `- **Testing**: ${stack.testing}` : "",
        "",
        conventions ? `## Conventions\n\n${conventions}` : "",
        "",
        context ? `## Domain Knowledge\n\n${context}` : "",
      ]
        .filter(Boolean)
        .join("\n");
      writeFileSync(join(cr3wDir, "context.md"), contextContent, "utf-8");

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              {
                status: "created",
                files: [join(cr3wDir, "workspace.yaml"), join(cr3wDir, "context.md")],
                projectName: name,
                note: "Project onboarded. You can now use resolve_project_context to load this config.",
              },
              null,
              2
            ),
          },
        ],
      };
    }
  );
}

function scanProjectDirectory(path: string): DetectedStack {
  const result: DetectedStack = { repos: [] };
  const entries = readdirSync(path, { withFileTypes: true });
  const files = entries.filter((e) => e.isFile()).map((e) => e.name);
  const dirs = entries.filter((e) => e.isDirectory()).map((e) => e.name);

  // Detect from root-level files
  if (files.some((f) => f.endsWith(".csproj") || f.endsWith(".sln"))) {
    result.backend = "dotnet";
  }
  if (files.includes("angular.json")) {
    result.frontend = "angular";
  }
  if (files.includes("package.json") && !result.frontend) {
    // Check if it's a React project
    const pkgPath = join(path, "package.json");
    try {
      const pkg = JSON.parse(readFileSync(pkgPath, "utf-8"));
      const allDeps = { ...pkg.dependencies, ...pkg.devDependencies };
      if (allDeps.react) result.frontend = "react";
      if (allDeps.vue) result.frontend = "vue";
      if (allDeps.jest) result.testing = "jest";
      if (allDeps.vitest) result.testing = "vitest";
    } catch { /* ignore */ }
  }

  // Scan subdirectories for repos
  for (const dir of dirs) {
    if (dir.startsWith(".") || dir === "node_modules" || dir === "dist") continue;
    const subPath = join(path, dir);
    const subEntries = readdirSync(subPath).filter((f) => typeof f === "string");

    let tech: string[] = [];
    let type = "unknown";

    if (subEntries.some((f) => f.endsWith(".csproj") || f.endsWith(".sln"))) {
      tech.push(".NET");
      type = "api";
    }
    if (subEntries.includes("angular.json")) {
      tech.push("Angular");
      type = "ui";
    }
    if (subEntries.includes("package.json")) {
      const subPkgPath = join(subPath, "package.json");
      try {
        const pkg = JSON.parse(readFileSync(subPkgPath, "utf-8"));
        const allDeps = { ...pkg.dependencies, ...pkg.devDependencies };
        if (allDeps.react) { tech.push("React"); type = "ui"; }
        if (allDeps.vue) { tech.push("Vue"); type = "ui"; }
        if (allDeps.express || allDeps.fastify || allDeps.koa) { tech.push("Node.js"); type = "api"; }
      } catch { /* ignore */ }
    }

    if (tech.length > 0) {
      result.repos.push({ name: dir, path: dir, tech, type });
    }
  }

  return result;
}

function generateWorkspaceYaml(
  name: string,
  detected: DetectedStack,
  overrides?: { description?: string; stack?: any; conventions?: string }
): string {
  const lines: string[] = [
    `project: "${name}"`,
    `description: "${overrides?.description || ""}"`,
    "",
    "stack:",
    `  backend: ${overrides?.stack?.backend || detected.backend || "none"}`,
    `  frontend: ${overrides?.stack?.frontend || detected.frontend || "none"}`,
    `  testing: ${overrides?.stack?.testing || detected.testing || "none"}`,
    "",
  ];

  if (detected.repos.length > 0) {
    lines.push("repos:");
    for (const repo of detected.repos) {
      lines.push(`  - name: ${repo.name}`);
      lines.push(`    path: ${repo.path}`);
      lines.push(`    tech: [${repo.tech.map((t) => `"${t}"`).join(", ")}]`);
      lines.push(`    type: ${repo.type}`);
    }
    lines.push("");
  }

  if (overrides?.conventions) {
    lines.push("conventions:");
    lines.push(`  notes: "${overrides.conventions}"`);
    lines.push("");
  }

  lines.push("task_management:");
  lines.push('  tool: "none"');

  return lines.join("\n") + "\n";
}
```

- [ ] **Step 2: Commit**

```bash
git add src/tools/onboard.ts
git commit -m "feat: add onboard tools (onboard_project, finalize_onboard)

- onboard_project: scans directory, detects tech stack, returns questions or auto-generates
- finalize_onboard: writes .cr3w/ config from collected answers
- Includes project scanner that detects .NET, React, Angular, Node.js"
```

---

### Task 7: Doctor Tool

**Files:**

- Create: `src/tools/doctor.ts`

- [ ] **Step 1: Create src/tools/doctor.ts**

```typescript
import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { loadMachineConfig } from "../lib/config.js";
import { findProjectRoot, MACHINE_CONFIG_PATH, SKILLS_DIR, PACKAGE_ROOT } from "../lib/paths.js";
import { listSkills } from "../lib/content.js";

interface CheckResult {
  name: string;
  status: "ok" | "warning" | "error";
  message?: string;
}

export function registerDoctorTool(server: McpServer): void {
  server.tool(
    "doctor",
    "Validate CR3W setup health. Checks machine config, project config, skill files, and connectivity.",
    { path: z.string().optional().describe("Project path to check (defaults to CWD)") },
    async ({ path }) => {
      const checks: CheckResult[] = [];
      const startPath = path || process.cwd();

      // Check 1: Machine config
      if (existsSync(MACHINE_CONFIG_PATH)) {
        try {
          const raw = readFileSync(MACHINE_CONFIG_PATH, "utf-8");
          JSON.parse(raw);
          checks.push({ name: "machine_config", status: "ok", message: MACHINE_CONFIG_PATH });
        } catch {
          checks.push({ name: "machine_config", status: "error", message: "Invalid JSON in config file" });
        }
      } else {
        checks.push({ name: "machine_config", status: "warning", message: `Not found at ${MACHINE_CONFIG_PATH}. Run resolve_machine_config to create.` });
      }

      // Check 2: Project config
      const projectRoot = findProjectRoot(startPath);
      if (projectRoot) {
        const workspacePath = join(projectRoot, ".cr3w", "workspace.yaml");
        if (existsSync(workspacePath)) {
          checks.push({ name: "project_config", status: "ok", message: workspacePath });
        } else {
          checks.push({ name: "project_config", status: "error", message: ".cr3w/ dir exists but workspace.yaml missing" });
        }

        // Check 3: Context file
        const contextPath = join(projectRoot, ".cr3w", "context.md");
        if (existsSync(contextPath)) {
          const content = readFileSync(contextPath, "utf-8");
          if (content.trim().length > 10) {
            checks.push({ name: "context_file", status: "ok", message: contextPath });
          } else {
            checks.push({ name: "context_file", status: "warning", message: "context.md exists but is nearly empty" });
          }
        } else {
          checks.push({ name: "context_file", status: "warning", message: "No .cr3w/context.md found" });
        }
      } else {
        checks.push({ name: "project_config", status: "warning", message: `No .cr3w/ found searching up from ${startPath}` });
        checks.push({ name: "context_file", status: "warning", message: "No project root found" });
      }

      // Check 4: Obsidian vault
      const machineConfig = loadMachineConfig();
      if (machineConfig.obsidianVault) {
        if (existsSync(machineConfig.obsidianVault)) {
          checks.push({ name: "obsidian_vault", status: "ok", message: machineConfig.obsidianVault });
        } else {
          checks.push({ name: "obsidian_vault", status: "error", message: `Path does not exist: ${machineConfig.obsidianVault}` });
        }
      } else {
        checks.push({ name: "obsidian_vault", status: "warning", message: "Not configured" });
      }

      // Check 5: Skills readable
      const skills = listSkills(SKILLS_DIR);
      if (skills.length > 0) {
        checks.push({ name: "skills_readable", status: "ok", message: `${skills.length} skills found` });
      } else {
        checks.push({ name: "skills_readable", status: "error", message: `No skills found in ${SKILLS_DIR}` });
      }

      // Check 6: Package root
      if (existsSync(join(PACKAGE_ROOT, "package.json"))) {
        const pkg = JSON.parse(readFileSync(join(PACKAGE_ROOT, "package.json"), "utf-8"));
        checks.push({ name: "version", status: "ok", message: `v${pkg.version}` });
      } else {
        checks.push({ name: "version", status: "error", message: "Cannot find package.json" });
      }

      // Determine overall status
      const hasErrors = checks.some((c) => c.status === "error");
      const hasWarnings = checks.some((c) => c.status === "warning");
      const status = hasErrors ? "errors" : hasWarnings ? "warnings" : "healthy";

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify({ status, checks }, null, 2),
          },
        ],
      };
    }
  );
}
```

- [ ] **Step 2: Commit**

```bash
git add src/tools/doctor.ts
git commit -m "feat: add doctor tool for health check validation

Checks: machine config, project config, context file, obsidian vault,
skills readability, and package version."
```

---

### Task 8: Instructions Generator Tool

**Files:**

- Create: `src/tools/instructions.ts`

- [ ] **Step 1: Create src/tools/instructions.ts**

```typescript
import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { listSkills, listChains } from "../lib/content.js";
import { SKILLS_DIR, CHAINS_DIR } from "../lib/paths.js";

export function registerInstructionsTool(server: McpServer): void {
  server.tool(
    "generate_instructions",
    "Generate an instruction file that tells an AI tool about available CR3W workflows and skills. Output can be copied to the tool's instruction file location.",
    { target: z.enum(["copilot", "claude", "generic"]).describe("Target AI tool format") },
    async ({ target }) => {
      const skills = listSkills(SKILLS_DIR);
      const workflows = listChains(CHAINS_DIR);

      const skillsList = skills.map((s) => `- ${s.name}: ${s.description}`).join("\n");
      const workflowsList = workflows
        .map((w) => `- "${w.name}" - call get_workflow("${w.name}")`)
        .join("\n");

      let content: string;

      switch (target) {
        case "copilot":
          content = generateCopilotInstructions(skillsList, workflowsList);
          break;
        case "claude":
          content = generateClaudeInstructions(skillsList, workflowsList);
          break;
        case "generic":
        default:
          content = generateGenericInstructions(skillsList, workflowsList);
          break;
      }

      const locationHint =
        target === "copilot"
          ? "Save to: ~/.copilot/copilot-instructions.md (global) or .github/copilot-instructions.md (per-project)"
          : target === "claude"
            ? "Save to: CLAUDE.md in your project root"
            : "Save to your AI tool's instruction file location";

      return {
        content: [
          {
            type: "text",
            text: `${locationHint}\n\n---\n\n${content}`,
          },
        ],
      };
    }
  );
}

function generateCopilotInstructions(skillsList: string, workflowsList: string): string {
  return `# CR3W Toolkit

You have access to the CR3W MCP server which provides development workflows, skills, and project context.

## Workflow triggers:

When the user asks to perform one of these tasks, call the corresponding get_workflow tool:

${workflowsList}

## Available skills (load from MCP resources when the task matches):

${skillsList}

## Project context:

Call resolve_project_context() to get the current project's tech stack, repos, and domain knowledge before starting implementation work.

## Usage:

1. For workflows: call get_workflow with the workflow name, then follow the returned steps
2. For skills: read the corresponding MCP resource (cr3w://skills/{name}) when the task matches
3. For project info: call resolve_project_context() at the start of implementation tasks
`;
}

function generateClaudeInstructions(skillsList: string, workflowsList: string): string {
  return `# CR3W Toolkit (MCP)

This project uses the CR3W MCP server for development workflows and skills.

## Available workflows:

${workflowsList}

## Available skills:

${skillsList}

## Usage:

- Call get_workflow("name") to get step-by-step instructions for a workflow
- Read MCP resources (cr3w://skills/{name}) for implementation patterns
- Call resolve_project_context() for project-specific config and domain knowledge
`;
}

function generateGenericInstructions(skillsList: string, workflowsList: string): string {
  return `# CR3W Development Toolkit

Available via MCP server. Provides workflows, skills, and project context.

## Workflows:

${workflowsList}

## Skills:

${skillsList}

## Key tools:

- get_workflow(name) - Get workflow steps with agent instructions
- get_agent_instructions(name) - Get specific agent instructions
- list_available(type) - List skills/workflows/agents
- resolve_project_context(path?) - Get project config and domain context
- resolve_machine_config() - Get machine-level settings
- doctor(path?) - Validate setup health
- onboard_project(path) - Set up CR3W for a new project
`;
}
```

- [ ] **Step 2: Commit**

```bash
git add src/tools/instructions.ts
git commit -m "feat: add generate_instructions tool

Generates AI-tool-specific instruction files (copilot, claude, generic)
listing available workflows and skills."
```

---

### Task 9: Resource Providers (Skills, Agents, Workflows)

**Files:**

- Create: `src/resources/skills.ts`
- Create: `src/resources/agents.ts`
- Create: `src/resources/workflows.ts`

- [ ] **Step 1: Create src/resources/skills.ts**

```typescript
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { listSkills, readSkillContent } from "../lib/content.js";
import { SKILLS_DIR } from "../lib/paths.js";

export function registerSkillResources(server: McpServer): void {
  // Register a resource for each skill
  const skills = listSkills(SKILLS_DIR);

  for (const skill of skills) {
    server.resource(
      `skill-${skill.name}`,
      `cr3w://skills/${skill.name}`,
      {
        description: skill.description,
        mimeType: "text/markdown",
      },
      async () => {
        const content = readSkillContent(SKILLS_DIR, skill.name);
        return {
          contents: [
            {
              uri: `cr3w://skills/${skill.name}`,
              mimeType: "text/markdown",
              text: content || `Skill "${skill.name}" content not found.`,
            },
          ],
        };
      }
    );
  }
}
```

- [ ] **Step 2: Create src/resources/agents.ts**

```typescript
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { readFileSync } from "node:fs";
import { listAgents } from "../lib/content.js";
import { AGENTS_DIR } from "../lib/paths.js";

export function registerAgentResources(server: McpServer): void {
  const agents = listAgents(AGENTS_DIR);

  for (const agent of agents) {
    server.resource(
      `agent-${agent.name}`,
      `cr3w://agents/${agent.name}`,
      {
        description: agent.description || `Agent: ${agent.name}`,
        mimeType: "text/markdown",
      },
      async () => {
        const content = readFileSync(agent.filePath, "utf-8");
        return {
          contents: [
            {
              uri: `cr3w://agents/${agent.name}`,
              mimeType: "text/markdown",
              text: content,
            },
          ],
        };
      }
    );
  }
}
```

- [ ] **Step 3: Create src/resources/workflows.ts**

```typescript
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { readFileSync } from "node:fs";
import { listChains } from "../lib/content.js";
import { CHAINS_DIR } from "../lib/paths.js";

export function registerWorkflowResources(server: McpServer): void {
  const chains = listChains(CHAINS_DIR);

  for (const chain of chains) {
    server.resource(
      `workflow-${chain.name}`,
      `cr3w://workflows/${chain.name}`,
      {
        description: chain.description || `Workflow: ${chain.name}`,
        mimeType: "text/markdown",
      },
      async () => {
        const content = readFileSync(chain.filePath, "utf-8");
        return {
          contents: [
            {
              uri: `cr3w://workflows/${chain.name}`,
              mimeType: "text/markdown",
              text: content,
            },
          ],
        };
      }
    );
  }
}
```

- [ ] **Step 4: Commit**

```bash
git add src/resources/
git commit -m "feat: add MCP resource providers for skills, agents, and workflows

Each skill, agent, and chain is exposed as a cr3w:// resource
that AI tools can pull on-demand for token-efficient context loading."
```

---

### Task 10: MCP Prompts

**Files:**

- Create: `src/prompts/index.ts`

- [ ] **Step 1: Create src/prompts/index.ts**

```typescript
import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { readFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import { PROMPTS_DIR, CHAINS_DIR } from "../lib/paths.js";
import { parseFrontmatter } from "../lib/content.js";

export function registerPrompts(server: McpServer): void {
  server.prompt(
    "implement",
    "Implement a feature using the full workflow (research, plan, implement, test, validate)",
    { feature: z.string().describe("Feature description") },
    ({ feature }) => {
      return {
        messages: [
          {
            role: "user",
            content: {
              type: "text",
              text: `Implement this feature using the CR3W implement workflow:\n\n${feature}\n\nCall get_workflow("feature-implementation") to get the step-by-step process, then execute each step.`,
            },
          },
        ],
      };
    }
  );

  server.prompt(
    "fix-bug",
    "Investigate and fix a bug using the CR3W bug-fix workflow",
    { description: z.string().describe("Bug description") },
    ({ description }) => {
      return {
        messages: [
          {
            role: "user",
            content: {
              type: "text",
              text: `Fix this bug using the CR3W bug-fix workflow:\n\n${description}\n\nCall get_workflow("bug-fix") to get the investigation and fix process, then execute each step.`,
            },
          },
        ],
      };
    }
  );

  server.prompt(
    "ticket",
    "Write a work item ticket (story, bug, task)",
    { description: z.string().describe("What the ticket should cover") },
    ({ description }) => {
      return {
        messages: [
          {
            role: "user",
            content: {
              type: "text",
              text: `Create a ticket for:\n\n${description}\n\nCall get_workflow("investigate-and-ticket") for the process, or call get_agent_instructions("ticket-writer") for ticket formatting guidelines. Use resolve_project_context() to understand the project context.`,
            },
          },
        ],
      };
    }
  );

  server.prompt(
    "weekly-report",
    "Generate a weekly engineering report",
    { project: z.string().optional().describe("Project name (optional)") },
    ({ project }) => {
      const projectNote = project ? ` for project "${project}"` : "";
      return {
        messages: [
          {
            role: "user",
            content: {
              type: "text",
              text: `Generate a weekly engineering report${projectNote}.\n\nCall get_workflow("weekly-report") for the process. Use resolve_project_context() to find repos and git author, then scan git logs for the past week.`,
            },
          },
        ],
      };
    }
  );

  server.prompt(
    "investigate",
    "Deep technical investigation of a topic",
    { topic: z.string().describe("Topic to investigate") },
    ({ topic }) => {
      return {
        messages: [
          {
            role: "user",
            content: {
              type: "text",
              text: `Investigate this topic:\n\n${topic}\n\nCall get_workflow("investigate-and-plan") for a structured investigation process, or use get_agent_instructions("investigator") for investigation guidelines.`,
            },
          },
        ],
      };
    }
  );
}
```

- [ ] **Step 2: Commit**

```bash
git add src/prompts/
git commit -m "feat: add MCP prompt definitions

Registers implement, fix-bug, ticket, weekly-report, and investigate
as MCP prompts for clients that support them."
```

---

### Task 11: Build, Test, and Verify

**Files:**

- Modify: `src/index.ts` (if needed for import fixes)

- [ ] **Step 1: Run the build**

```bash
npm run build
```

Expected: Successful build producing `dist/index.js` with the shebang line.

- [ ] **Step 2: Fix any build errors**

If there are type errors or import issues, fix them. Common issues:

- Missing `.js` extensions on relative imports (ESM requires them)
- Type mismatches with MCP SDK API

- [ ] **Step 3: Test the server starts**

```bash
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}' | node dist/index.js
```

Expected: Server responds with its capabilities (tools, resources, prompts listed).

- [ ] **Step 4: Test list_available tool call**

```bash
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"list_available","arguments":{"type":"skills"}}}' | node dist/index.js
```

Expected: JSON response listing the 7-8 skills with names and descriptions.

- [ ] **Step 5: Commit if any fixes were needed**

```bash
git add -A
git commit -m "fix: resolve build errors and verify MCP server starts"
```

---

### Task 12: Update README and Finalize

**Files:**

- Modify: `README.md`

- [ ] **Step 1: Replace README.md with MCP-focused documentation**

Replace the entire README content with documentation for the MCP server:

```markdown
# CR3W - MCP Development Toolkit

CR3W (crew) is an MCP server that provides development skills, workflows, and project context to AI tools. Install it once and get access to implementation patterns, workflow automation, and project management across .NET, React, and Angular projects.

## Quick Start

### 1. Build (first time)

```bash
git clone https://github.com/igor-lukashenya/cr3w.git
cd cr3w
npm install
npm run build
```

### 2. Configure in your AI tool

**Copilot CLI** - add to your MCP config:

```json
{
  "servers": {
    "cr3w": {
      "command": "node",
      "args": ["/path/to/cr3w/dist/index.js"],
      "env": {
        "CR3W_OBSIDIAN_VAULT": "/path/to/vault",
        "CR3W_GIT_AUTHOR": "your-github-username"
      }
    }
  }
}
```

**From GitHub (no local clone needed):**

```json
{
  "servers": {
    "cr3w": {
      "command": "npx",
      "args": ["-y", "github:igor-lukashenya/cr3w"],
      "env": {
        "CR3W_GIT_AUTHOR": "your-github-username"
      }
    }
  }
}
```

### 3. Set up a project

Tell your AI tool: "Set up cr3w for this project" - it will scan the directory and generate `.cr3w/` config.

## What It Provides

### Tools

| Tool | Purpose |
|------|---------|
| `get_workflow` | Get step-by-step workflow instructions |
| `get_agent_instructions` | Get agent role instructions |
| `list_available` | List skills, workflows, or agents |
| `resolve_project_context` | Get project config and domain knowledge |
| `resolve_machine_config` | Get machine-level settings |
| `onboard_project` | Set up CR3W for a new project |
| `finalize_onboard` | Complete interactive onboarding |
| `doctor` | Validate setup health |
| `generate_instructions` | Generate AI-tool instruction file |

### Resources (on-demand knowledge)

- `cr3w://skills/{name}` - Implementation patterns (cqrs-dotnet, react-ui, angular-ui, etc.)
- `cr3w://agents/{name}` - Agent role instructions
- `cr3w://workflows/{name}` - Multi-step workflow definitions

### Prompts

- `implement` - Full feature implementation workflow
- `fix-bug` - Bug investigation and fix
- `ticket` - Write a work item ticket
- `weekly-report` - Engineering weekly report
- `investigate` - Deep technical investigation

## Configuration

### Project config (committed to repo)

```
my-project/.cr3w/
  workspace.yaml    # Tech stack, repos, conventions
  context.md        # Domain knowledge
```

### Machine config (per-machine)

`~/.cr3w/config.json`:

```json
{
  "obsidianVault": "/path/to/vault",
  "gitAuthor": "your-username",
  "projects": {
    "my-app": "/path/to/my-app"
  }
}
```

### Environment variable overrides

- `CR3W_OBSIDIAN_VAULT` - Obsidian vault path
- `CR3W_GIT_AUTHOR` - Git author username
- `CR3W_PROJECTS_ROOT` - Projects root directory

## Available Skills

| Skill | Use When |
|-------|----------|
| `cqrs-dotnet` | .NET CQRS backend features |
| `service-layer-dotnet` | .NET service/repository pattern |
| `react-ui` | React frontend features |
| `angular-ui` | Angular frontend features |
| `dotnet-testing` | .NET tests (xUnit, NSubstitute) |
| `workspace-integration` | Project structure resolution |
| `ticket-writer` | Creating work item tickets |

## Development

```bash
# Watch mode (rebuild on changes)
npm run dev

# Point your AI tool to local build:
# "command": "node", "args": ["C:/My Projects/cr3w/dist/index.js"]
```

## License

MIT

```

- [ ] **Step 2: Final commit**

```bash
git add -A
git commit -m "docs: update README for MCP server

Replace Pi-specific documentation with MCP server installation,
configuration, and usage instructions."
```

---

### Task 13: End-to-End Verification

- [ ] **Step 1: Clean build**

```bash
rm -rf dist
npm run build
```

Expected: Clean build with no errors, `dist/index.js` exists.

- [ ] **Step 2: Verify server starts and lists tools**

```bash
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}' | node dist/index.js
```

Expected: Response includes tools list with all 9 tools.

- [ ] **Step 3: Verify resources are listed**

```bash
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"resources/list","params":{}}' | node dist/index.js
```

Expected: Response lists all skill, agent, and workflow resources with cr3w:// URIs.

- [ ] **Step 4: Verify a workflow loads correctly**

```bash
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"get_workflow","arguments":{"name":"weekly-report"}}}' | node dist/index.js
```

Expected: Returns the weekly-report chain steps with agent instructions.

- [ ] **Step 5: Verify doctor tool works**

```bash
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"doctor","arguments":{}}}' | node dist/index.js
```

Expected: Returns health check results (skills_readable: ok, version: ok).

- [ ] **Step 6: Run markdown lint**

```bash
npm run lint
```

Expected: No lint errors (or only pre-existing ones in unchanged files).

- [ ] **Step 7: Final commit (if any fixes)**

```bash
git add -A
git commit -m "fix: final adjustments from end-to-end verification"
```
