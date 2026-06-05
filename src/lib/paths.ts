import { dirname, resolve, join } from "node:path";
import { fileURLToPath } from "node:url";
import { existsSync } from "node:fs";
import { homedir } from "node:os";

// @ts-ignore - this file is ESM at runtime, but ad-hoc single-file tsc defaults to CommonJS.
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
