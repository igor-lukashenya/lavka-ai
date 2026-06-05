import { readdirSync, mkdirSync, writeFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import { homedir } from "node:os";
import { AGENTS_DIR, parseAgentFile, transformForCopilot, transformForPi } from "../lib/transform.js";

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

