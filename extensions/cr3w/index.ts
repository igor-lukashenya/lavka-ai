import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";
import { resolve, join, dirname } from "node:path";
import { existsSync, readFileSync, mkdirSync, readdirSync, copyFileSync, unlinkSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";

// Resolve the package root (where this extension lives)
function resolvePackageRoot(): string {
  // Handle both Unix and Windows file:// URLs
  const url = new URL(import.meta.url);
  let filePath: string;
  if (process.platform === "win32") {
    // file:///C:/path -> C:/path
    filePath = url.pathname.replace(/^\//, "").replace(/%20/g, " ");
  } else {
    filePath = url.pathname;
  }
  // Go up from extensions/cr3w/index.ts -> extensions/cr3w -> extensions -> cr3w (package root)
  return resolve(dirname(filePath), "..", "..");
}

const CR3W_ROOT = resolvePackageRoot();

// ═══════════════════════════════════════════════════════════════════════════
// Sync agents and chains to Pi discovery directories
// Pi packages can register extensions, skills, prompts, and themes - but NOT
// agents or chains. Those are discovered by pi-subagents from:
//   ~/.pi/agent/agents/**/*.md   (user scope)
//   ~/.pi/agent/chains/**/*.chain.md   (user scope)
// This function syncs CR3W agents and chains on every extension load.
// ═══════════════════════════════════════════════════════════════════════════

function syncAgentsAndChains(): { agents: number; chains: number; errors: string[] } {
  const piAgentDir = join(homedir(), ".pi", "agent");
  const targetAgentsDir = join(piAgentDir, "agents", "cr3w");
  const targetChainsDir = join(piAgentDir, "chains", "cr3w");
  const sourceAgentsDir = join(CR3W_ROOT, "agents");
  const sourceChainsDir = join(CR3W_ROOT, "chains");

  const errors: string[] = [];
  let agentCount = 0;
  let chainCount = 0;

  // Ensure target directories exist
  try {
    mkdirSync(targetAgentsDir, { recursive: true });
    mkdirSync(targetChainsDir, { recursive: true });
  } catch (e: any) {
    errors.push(`Failed to create directories: ${e.message}`);
    return { agents: 0, chains: 0, errors };
  }

  // Sync agents: copy from package, strip cr3w- prefix from filename and name field
  if (existsSync(sourceAgentsDir)) {
    const sourceFiles = readdirSync(sourceAgentsDir).filter(f => f.endsWith(".md"));
    const targetFiles = new Set(readdirSync(targetAgentsDir).filter(f => f.endsWith(".md")));
    const syncedFiles = new Set<string>();

    for (const file of sourceFiles) {
      try {
        const targetFile = file.replace(/^cr3w-/, "");
        syncedFiles.add(targetFile);
        const source = join(sourceAgentsDir, file);
        const target = join(targetAgentsDir, targetFile);
        let content = readFileSync(source, "utf-8");
        // Strip cr3w- prefix from the name field in frontmatter
        content = content.replace(/^(name:\s*)cr3w-/m, "$1");
        // Check if target needs updating
        if (existsSync(target)) {
          const existing = readFileSync(target, "utf-8");
          if (existing === content) continue; // Already up to date
        }
        // Write with transformed content (can't use copyFileSync due to name transform)
        writeFileSync(target, content, "utf-8");
        agentCount++;
      } catch (e: any) {
        errors.push(`Agent ${file}: ${e.message}`);
      }
    }

    // Remove agents that no longer exist in the package (e.g., renamed/deleted)
    for (const orphan of targetFiles) {
      if (!syncedFiles.has(orphan)) {
        try {
          unlinkSync(join(targetAgentsDir, orphan));
        } catch { /* ignore cleanup errors */ }
      }
    }
  }

  // Sync chains: direct copy (no name transformation needed)
  if (existsSync(sourceChainsDir)) {
    const sourceFiles = readdirSync(sourceChainsDir).filter(f => f.endsWith(".chain.md"));
    const targetFiles = new Set(readdirSync(targetChainsDir).filter(f => f.endsWith(".chain.md")));
    const syncedFiles = new Set<string>();

    for (const file of sourceFiles) {
      try {
        syncedFiles.add(file);
        const source = join(sourceChainsDir, file);
        const target = join(targetChainsDir, file);
        const sourceContent = readFileSync(source, "utf-8");
        // Check if target needs updating
        if (existsSync(target)) {
          const existing = readFileSync(target, "utf-8");
          if (existing === sourceContent) continue;
        }
        copyFileSync(source, target);
        chainCount++;
      } catch (e: any) {
        errors.push(`Chain ${file}: ${e.message}`);
      }
    }

    // Remove chains that no longer exist in the package
    for (const orphan of targetFiles) {
      if (!syncedFiles.has(orphan)) {
        try {
          unlinkSync(join(targetChainsDir, orphan));
        } catch { /* ignore cleanup errors */ }
      }
    }
  }

  return { agents: agentCount, chains: chainCount, errors };
}

// Run sync on extension load
const syncResult = syncAgentsAndChains();

export default function (pi: ExtensionAPI) {
  // ─────────────────────────────────────────────────────────────────────────
  // Register the cr3w:root tool - lets the LLM find package files
  // ─────────────────────────────────────────────────────────────────────────
  pi.registerTool({
    name: "cr3w_resolve",
    label: "CR3W Resolve",
    description:
      "Resolves CR3W package paths and project configuration. " +
      "Use action 'root' to get the cr3w package root path. " +
      "Use action 'project' to get the current project's cr3w config. " +
      "Use action 'machine' to get machine-level settings.",
    parameters: Type.Object({
      action: Type.Union([
        Type.Literal("root"),
        Type.Literal("project"),
        Type.Literal("machine"),
      ], { description: "What to resolve: 'root' for package path, 'project' for project config, 'machine' for machine settings" }),
    }),
    async execute(_toolCallId, params) {
      switch (params.action) {
        case "root":
          return {
            content: [{ type: "text", text: CR3W_ROOT }],
            details: { root: CR3W_ROOT },
          };

        case "project": {
          const projectConfig = resolveProjectConfig();
          return {
            content: [{ type: "text", text: JSON.stringify(projectConfig, null, 2) }],
            details: projectConfig,
          };
        }

        case "machine": {
          const machineConfig = loadMachineConfig();
          return {
            content: [{ type: "text", text: JSON.stringify(machineConfig, null, 2) }],
            details: machineConfig,
          };
        }
      }
    },
  });

  // ─────────────────────────────────────────────────────────────────────────
  // /cr3w:onboard - Interactive project onboarding
  // ─────────────────────────────────────────────────────────────────────────
  pi.registerCommand("cr3w:onboard", {
    description: "Onboard a new project - scan directory, ask questions, generate .pi/ config",
    handler: async (args, ctx) => {
      const targetDir = args?.trim() || ctx.cwd;
      const prompt = buildOnboardPrompt(targetDir);
      pi.sendUserMessage(prompt);
    },
  });

  // ─────────────────────────────────────────────────────────────────────────
  // /cr3w:doctor - Validate setup
  // ─────────────────────────────────────────────────────────────────────────
  pi.registerCommand("cr3w:doctor", {
    description: "Validate CR3W setup - check config, paths, and project health",
    handler: async (_args, ctx) => {
      const prompt = buildDoctorPrompt(ctx.cwd);
      pi.sendUserMessage(prompt);
    },
  });

  // ─────────────────────────────────────────────────────────────────────────
  // /cr3w:init - Quick init for current directory
  // ─────────────────────────────────────────────────────────────────────────
  pi.registerCommand("cr3w:init", {
    description: "Quick-init CR3W config in the current project directory",
    handler: async (args, ctx) => {
      const projectName = args?.trim() || "";
      const prompt = buildInitPrompt(ctx.cwd, projectName);
      pi.sendUserMessage(prompt);
    },
  });

  // ─────────────────────────────────────────────────────────────────────────
  // /cr3w:report - Generate weekly report
  // ─────────────────────────────────────────────────────────────────────────
  pi.registerCommand("cr3w:report", {
    description: "Generate a weekly report for a project",
    handler: async (args, ctx) => {
      const prompt = buildReportPrompt(args?.trim() || "", ctx.cwd);
      pi.sendUserMessage(prompt);
    },
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Event: Inject CR3W context on session start
  // ─────────────────────────────────────────────────────────────────────────
  pi.on("session_start", async (_event, ctx) => {
    // Check if current directory has a cr3w project config
    const configPath = join(ctx.cwd, ".pi", "cr3w", "workspace.yaml");
    if (existsSync(configPath)) {
      ctx.ui.setStatus("cr3w", "cr3w");
    }

    // Log sync results if anything changed
    if (syncResult.agents > 0 || syncResult.chains > 0) {
      const parts: string[] = [];
      if (syncResult.agents > 0) parts.push(`${syncResult.agents} agents`);
      if (syncResult.chains > 0) parts.push(`${syncResult.chains} chains`);
      ctx.ui.setStatus("cr3w-sync", `cr3w synced ${parts.join(", ")}`);
    }
    if (syncResult.errors.length > 0) {
      ctx.ui.setStatus("cr3w-sync-error", `cr3w sync errors: ${syncResult.errors.join("; ")}`);
    }
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Event: Inject CR3W root path into system prompt so prompts can reference
  // agent/chain files directly without calling cr3w_resolve first
  // ─────────────────────────────────────────────────────────────────────────
  pi.on("before_agent_start", async (event, _ctx) => {
    const cr3wContext = `\n\nCR3W package root: ${CR3W_ROOT}`;
    return {
      systemPrompt: event.systemPrompt + cr3wContext,
    };
  });
}

// ═══════════════════════════════════════════════════════════════════════════
// Helper functions
// ═══════════════════════════════════════════════════════════════════════════

function getMachineConfigPath(): string {
  return join(homedir(), ".pi", "agent", "cr3w.json");
}

function loadMachineConfig(): Record<string, any> {
  const configPath = getMachineConfigPath();
  if (!existsSync(configPath)) {
    return { _path: configPath, _exists: false };
  }
  try {
    const raw = readFileSync(configPath, "utf-8");
    const config = JSON.parse(raw);
    return { ...config, _path: configPath, _exists: true };
  } catch {
    return { _path: configPath, _exists: false, _error: "Failed to parse" };
  }
}

function resolveProjectConfig(): Record<string, any> {
  const cwd = process.cwd();
  const result: Record<string, any> = { cwd, cr3wRoot: CR3W_ROOT };

  // Check for .pi/cr3w/workspace.yaml
  const workspacePath = join(cwd, ".pi", "cr3w", "workspace.yaml");
  if (existsSync(workspacePath)) {
    result.workspace = workspacePath;
    result.hasConfig = true;
  } else {
    result.hasConfig = false;
  }

  // Check for .pi/cr3w/context.md
  const contextPath = join(cwd, ".pi", "cr3w", "context.md");
  if (existsSync(contextPath)) {
    result.context = contextPath;
  }

  // Check for AGENTS.md
  const agentsPath = join(cwd, "AGENTS.md");
  if (existsSync(agentsPath)) {
    result.agentsMd = agentsPath;
  }

  // Load machine config for path resolution
  const machineConfig = loadMachineConfig();
  if (machineConfig._exists) {
    result.machineConfig = getMachineConfigPath();
    if (machineConfig.obsidianVault) {
      result.obsidianVault = machineConfig.obsidianVault;
    }
  }

  return result;
}

function buildOnboardPrompt(targetDir: string): string {
  return `You are onboarding a new project into CR3W. Follow this process:

## Step 1: Scan the Project

Scan the directory: ${targetDir}

Look for:
- Git repos (find .git directories)
- Tech stack (.csproj for .NET, package.json for JS/TS, angular.json, etc.)
- Project structure (monorepo vs multi-repo)
- Existing CI/CD config
- Database migrations
- Shared libraries in use

## Step 2: Ask Questions

Based on what you find, ask me:
1. Confirm the project name (suggest one from directory/repo names)
2. Customer name (if applicable)
3. Task management tool (Jira / Azure DevOps / GitHub / none)
4. If using a tracker: project key or repo identifier and base URL
5. Confirm detected repos and their types (api/ui/lib/service)
6. Where to store generated artifacts (Knowledge Base path, or default to .pi/cr3w/)
7. Shared library dependencies (if any detected)
8. Any conventions or formatting rules I want to document

## Step 3: Generate Configuration

Create these files in the project root:

### .pi/cr3w/workspace.yaml
Use the template from: ${CR3W_ROOT}/templates/workspace.yaml

### .pi/cr3w/context.md
Use the template from: ${CR3W_ROOT}/templates/context.md

### AGENTS.md (at project root)
Use the template from: ${CR3W_ROOT}/templates/AGENTS.md

### .pi/settings.json
\`\`\`json
{
  "sessionDir": ".pi/sessions"
}
\`\`\`

### .pi/.gitignore
\`\`\`
sessions/
cr3w-backups/
\`\`\`

## Step 4: Register in Machine Config

After generating files, update the machine config at: ${getMachineConfigPath()}
Add the project path mapping so other CR3W tools can find it.

If the machine config doesn't exist yet, create it with the structure:
\`\`\`json
{
  "obsidianVault": "",
  "gitAuthor": "",
  "projects": {
    "project-name": "${targetDir}"
  }
}
\`\`\`

Start by scanning the directory now.`;
}

function buildDoctorPrompt(cwd: string): string {
  const machineConfigPath = getMachineConfigPath();
  return `Run a health check on the CR3W setup. Check the following:

## Machine Config
- Read: ${machineConfigPath}
- Verify it exists and has valid JSON
- Check that obsidianVault path exists (if set)
- Check that all project paths in "projects" exist

## Current Project (${cwd})
- Check for .pi/cr3w/workspace.yaml - validate it has required fields
- Check for .pi/cr3w/context.md - verify it's not empty
- Check for AGENTS.md - verify it exists
- Check for .pi/settings.json - verify it's valid JSON
- Check that configured repos actually exist on disk

## CR3W Package
- Package root: ${CR3W_ROOT}
- Verify skills/ directory has SKILL.md files
- Verify prompts/ directory has .md files
- Verify templates/ directory exists

Report findings in a clear table format with status icons.`;
}

function buildInitPrompt(cwd: string, projectName: string): string {
  return `Quick-initialize CR3W config for this project directory: ${cwd}
${projectName ? `Project name: ${projectName}` : "Detect project name from directory structure."}

Scan the directory, detect the tech stack and repos, then generate minimal CR3W config files:
- .pi/cr3w/workspace.yaml
- .pi/cr3w/context.md
- AGENTS.md
- .pi/settings.json
- .pi/.gitignore

Use templates from: ${CR3W_ROOT}/templates/

Don't ask questions - use sensible defaults based on what you find. I can refine later.`;
}

function buildReportPrompt(args: string, cwd: string): string {
  return `You are acting as the weekly report generator. Read and follow the full instructions from:

\`\`\`bash
cat "${CR3W_ROOT}/agents/cr3w-reporter.md"
\`\`\`

CR3W package root: ${CR3W_ROOT}
Current directory: ${cwd}

Generate weekly report for: ${args || "the current project"}`;
}
