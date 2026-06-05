#!/usr/bin/env node
/**
 * One-time setup: copies CR3W agents to ~/.pi/agent/agents/cr3w/ so
 * pi-subagents can discover them. Runs automatically via postinstall
 * on `pi install` and `pi update`.
 *
 * Can also be run manually:
 *   node ~/.pi/agent/git/github.com/igor-lukashenya/cr3w/scripts/install-pi-agents.mjs
 */

import { existsSync, mkdirSync, rmSync, readdirSync, copyFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { homedir } from "node:os";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const packageRoot = join(__dirname, "..");
const sourceDir = join(packageRoot, "agents");
const destDir = join(homedir(), ".pi", "agent", "agents", "cr3w");

if (!existsSync(sourceDir)) {
  console.error(`Error: agents directory not found at ${sourceDir}`);
  process.exit(1);
}

// Remove stale destination and recreate as a real directory
if (existsSync(destDir)) {
  rmSync(destDir, { recursive: true, force: true });
}
mkdirSync(destDir, { recursive: true });

// Copy each agent file
const files = readdirSync(sourceDir).filter((f) => f.endsWith(".md"));
for (const file of files) {
  copyFileSync(join(sourceDir, file), join(destDir, file));
}

console.log(`Done. Installed ${files.length} agents -> ${destDir}`);
console.log(`Agents refresh automatically on: pi update`);
