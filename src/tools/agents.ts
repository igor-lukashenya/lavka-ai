import { readdirSync, mkdirSync, writeFileSync, existsSync, rmSync, symlinkSync, lstatSync } from "node:fs";
import { join } from "node:path";
import { homedir, platform } from "node:os";
import { AGENTS_DIR, parseAgentFile, transformForCopilot } from "../lib/transform.js";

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

function getPiAgentsLinkDir(): string {
  return join(homedir(), ".pi", "agent", "agents", "cr3w");
}

// Prefer Pi's own installed copy so `pi update` keeps agents current.
// Falls back to the npm-installed package if Pi hasn't installed it yet.
function getPiAgentsSourceDir(): string {
  const piInstalled = join(
    homedir(),
    ".pi",
    "agent",
    "git",
    "github.com",
    "igor-lukashenya",
    "cr3w",
    "agents"
  );
  return existsSync(piInstalled) ? piInstalled : AGENTS_DIR;
}

export function installAgents(
  target: InstallTarget,
  filter?: string[]
): InstallResult[] {
  const results: InstallResult[] = [];

  // Get all agent files for Copilot (Pi uses a symlink, no filter needed)
  const allFiles = readdirSync(AGENTS_DIR).filter((f) => f.endsWith(".md"));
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
    const linkDir = getPiAgentsLinkDir();
    const sourceDir = getPiAgentsSourceDir();
    const errors: string[] = [];

    try {
      // Remove existing directory or stale symlink/junction
      if (existsSync(linkDir)) {
        const stat = lstatSync(linkDir);
        if (stat.isSymbolicLink() || stat.isDirectory()) {
          rmSync(linkDir, { recursive: true, force: true });
        }
      }

      // Ensure parent directory exists
      mkdirSync(join(linkDir, ".."), { recursive: true });

      // Create junction on Windows, symlink on macOS/Linux
      const symlinkType = platform() === "win32" ? "junction" : "dir";
      symlinkSync(sourceDir, linkDir, symlinkType);
    } catch (e) {
      errors.push((e as Error).message);
    }

    const agentNames = errors.length === 0 && existsSync(linkDir)
      ? readdirSync(linkDir)
          .filter((f) => f.endsWith(".md"))
          .map((f) => f.replace(/\.md$/, ""))
      : [];

    results.push({ target: "pi", path: linkDir, agents: agentNames, errors });
  }

  return results;
}

export function listInstalledAgents(): {
  copilot: { exists: boolean; path: string; agents: string[] };
  pi: { exists: boolean; path: string; agents: string[]; isSymlink: boolean };
} {
  const copilotDir = getCopilotAgentsDir();
  const piDir = getPiAgentsLinkDir();

  const piExists = existsSync(piDir);
  const piIsSymlink = piExists
    ? lstatSync(piDir).isSymbolicLink() || lstatSync(piDir).isFIFO()
    : false;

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
      exists: piExists,
      path: piDir,
      isSymlink: piIsSymlink,
      agents: piExists
        ? readdirSync(piDir)
            .filter((f) => f.endsWith(".md"))
            .map((f) => f.replace(/\.md$/, ""))
        : [],
    },
  };
}

