#!/usr/bin/env node
/**
 * One-time setup: creates a symlink/junction so pi-subagents discovers CR3W agents.
 * Run from anywhere - no build step required.
 *
 * Usage:
 *   node ~/.pi/agent/git/github.com/igor-lukashenya/cr3w/scripts/install-pi-agents.mjs
 */

import { existsSync, mkdirSync, rmSync, symlinkSync, lstatSync, readdirSync } from "node:fs";
import { join, dirname } from "node:path";
import { homedir, platform } from "node:os";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const packageRoot = join(__dirname, "..");
const sourceDir = join(packageRoot, "agents");
const linkDir = join(homedir(), ".pi", "agent", "agents", "cr3w");

if (!existsSync(sourceDir)) {
  console.error(`Error: agents directory not found at ${sourceDir}`);
  process.exit(1);
}

// Remove existing directory or stale symlink
if (existsSync(linkDir)) {
  const stat = lstatSync(linkDir);
  if (stat.isSymbolicLink() || stat.isDirectory()) {
    rmSync(linkDir, { recursive: true, force: true });
    console.log(`Removed existing: ${linkDir}`);
  }
}

// Ensure parent exists
mkdirSync(join(linkDir, ".."), { recursive: true });

// Create junction on Windows, symlink on macOS/Linux
const symlinkType = platform() === "win32" ? "junction" : "dir";
symlinkSync(sourceDir, linkDir, symlinkType);

const count = readdirSync(sourceDir).filter((f) => f.endsWith(".md")).length;
console.log(`Done. Linked ${count} agents -> ${linkDir}`);
console.log(`Agents auto-update whenever you run: pi update`);
