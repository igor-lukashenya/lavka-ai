import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { z } from "zod";
import { readdirSync, mkdirSync, writeFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import { homedir } from "node:os";
import { AGENTS_DIR } from "../lib/paths.js";
import { parseAgentFile, transformForCopilot, transformForPi } from "../lib/transform.js";

export type InstallTarget = "copilot" | "pi" | "both";

export interface InstallResult {
  target: string;
  path: string;
  agents: string[];
  errors: string[];
}

function getCopilotAgentsDir(): string {
  return join(homedir(), ".copilot", "agents");
}

function getPiAgentsDir(): string {
  return join(homedir(), ".pi", "agent", "agents", "cr3w");
}

export function installAgents(
  target: InstallTarget,
  filter?: string[]
): InstallResult[] {
  const results: InstallResult[] = [];

  // Get all agent files
  const allFiles = readdirSync(AGENTS_DIR).filter((f) => f.endsWith(".md"));

  // Apply filter if provided
  const files = filter
    ? allFiles.filter((f) => {
        const name = f.replace(/\.md$/, "").replace(/^cr3w-/, "");
        return filter.includes(name) || filter.includes(f.replace(/\.md$/, ""));
      })
    : allFiles;

  if (target === "copilot" || target === "both") {
    const dir = getCopilotAgentsDir();
    mkdirSync(dir, { recursive: true });
    const installed: string[] = [];
    const errors: string[] = [];

    for (const file of files) {
      try {
        const agent = parseAgentFile(join(AGENTS_DIR, file));
        const transformed = transformForCopilot(agent);
        const outPath = join(dir, transformed.fileName);
        writeFileSync(outPath, transformed.content, "utf-8");
        installed.push(transformed.name);
      } catch (e) {
        errors.push(`${file}: ${(e as Error).message}`);
      }
    }

    results.push({ target: "copilot", path: dir, agents: installed, errors });
  }

  if (target === "pi" || target === "both") {
    const dir = getPiAgentsDir();
    mkdirSync(dir, { recursive: true });
    const installed: string[] = [];
    const errors: string[] = [];

    for (const file of files) {
      try {
        const agent = parseAgentFile(join(AGENTS_DIR, file));
        const transformed = transformForPi(agent);
        const outPath = join(dir, transformed.fileName);
        writeFileSync(outPath, transformed.content, "utf-8");
        installed.push(transformed.name);
      } catch (e) {
        errors.push(`${file}: ${(e as Error).message}`);
      }
    }

    results.push({ target: "pi", path: dir, agents: installed, errors });
  }

  return results;
}

export function listInstalledAgents(): {
  copilot: { exists: boolean; path: string; agents: string[] };
  pi: { exists: boolean; path: string; agents: string[] };
} {
  const copilotDir = getCopilotAgentsDir();
  const piDir = getPiAgentsDir();

  return {
    copilot: {
      exists: existsSync(copilotDir),
      path: copilotDir,
      agents: existsSync(copilotDir)
        ? readdirSync(copilotDir)
            .filter((f) => f.endsWith(".md"))
            .map((f) => f.replace(/\.md$/, ""))
        : [],
    },
    pi: {
      exists: existsSync(piDir),
      path: piDir,
      agents: existsSync(piDir)
        ? readdirSync(piDir)
            .filter((f) => f.endsWith(".md"))
            .map((f) => f.replace(/\.md$/, ""))
        : [],
    },
  };
}

export function registerAgentTools(server: McpServer): void {
  server.tool(
    "install_agents",
    "Install CR3W agents to Copilot CLI and/or Pi.dev. Transforms agent format for each platform.",
    {
      target: z
        .enum(["copilot", "pi", "both"])
        .describe("Target platform(s) to install agents to"),
      filter: z
        .array(z.string())
        .optional()
        .describe("Optional list of agent names to install (default: all)"),
    },
    async ({ target, filter }) => {
      const results = installAgents(target, filter);

      const lines: string[] = [];
      for (const r of results) {
        lines.push(`## ${r.target}`);
        lines.push(`Path: ${r.path}`);
        lines.push(`Installed: ${r.agents.length} agents`);
        if (r.agents.length > 0) {
          lines.push(r.agents.map((a) => `  - ${a}`).join("\n"));
        }
        if (r.errors.length > 0) {
          lines.push(`Errors:`);
          lines.push(r.errors.map((e) => `  - ${e}`).join("\n"));
        }
        lines.push("");
      }

      return { content: [{ type: "text", text: lines.join("\n") }] };
    }
  );

  server.tool(
    "list_installed_agents",
    "Show which CR3W agents are currently installed for Copilot CLI and Pi.dev",
    {},
    async () => {
      const status = listInstalledAgents();
      const lines: string[] = [];

      lines.push("## Copilot CLI");
      lines.push(`Path: ${status.copilot.path}`);
      if (status.copilot.exists && status.copilot.agents.length > 0) {
        lines.push(`Agents (${status.copilot.agents.length}):`);
        lines.push(status.copilot.agents.map((a) => `  - ${a}`).join("\n"));
      } else {
        lines.push("No agents installed");
      }
      lines.push("");

      lines.push("## Pi.dev");
      lines.push(`Path: ${status.pi.path}`);
      if (status.pi.exists && status.pi.agents.length > 0) {
        lines.push(`Agents (${status.pi.agents.length}):`);
        lines.push(status.pi.agents.map((a) => `  - ${a}`).join("\n"));
      } else {
        lines.push("No agents installed");
      }

      return { content: [{ type: "text", text: lines.join("\n") }] };
    }
  );
}
