import { existsSync, readFileSync, mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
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

  if (existsSync(MACHINE_CONFIG_PATH)) {
    try {
      const raw = readFileSync(MACHINE_CONFIG_PATH, "utf-8");
      const parsed = JSON.parse(raw);
      Object.assign(config, parsed);
    } catch {
      // Invalid JSON - return defaults
    }
  }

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
    if (line.trim().startsWith("#") || line.trim() === "") continue;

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

    const nestedMatch = line.match(/^  (\w[\w_]*)\s*:\s*(.*)$/);
    if (nestedMatch && currentKey) {
      if (typeof result[currentKey] !== "object" || Array.isArray(result[currentKey])) {
        result[currentKey] = {};
      }
      const [, key, value] = nestedMatch;
      result[currentKey][key] = value.replace(/^["']|["']$/g, "").trim();
      continue;
    }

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
