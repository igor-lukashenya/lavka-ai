/**
 * CR3W CLI - subcommand interface for non-MCP operations.
 * Usage:
 *   cr3w-mcp                     - Start MCP server (default, stdio)
 *   cr3w-mcp install-agents      - Install agents to Copilot/Pi
 *   cr3w-mcp list-agents         - Show installed agents
 */

import { installAgents, listInstalledAgents, InstallTarget } from "./tools/agents.js";

function printUsage(): void {
  console.log(`
CR3W Toolkit CLI

Usage:
  cr3w-mcp                              Start MCP server (stdio transport)
  cr3w-mcp install-agents [options]     Install agents to target platforms
  cr3w-mcp list-agents                  Show installed agents status

install-agents options:
  --target <copilot|pi|both>   Target platform (default: both)
  --filter <name1,name2,...>   Only install specific agents (comma-separated)
  --dry-run                    Show what would be installed without writing

Examples:
  cr3w-mcp install-agents --target copilot
  cr3w-mcp install-agents --target both --filter reporter,weekly-status
  cr3w-mcp list-agents
`);
}

function parseArgs(args: string[]): {
  command: string;
  target: InstallTarget;
  filter?: string[];
  dryRun: boolean;
} {
  const command = args[0] || "serve";
  let target: InstallTarget = "both";
  let filter: string[] | undefined;
  let dryRun = false;

  for (let i = 1; i < args.length; i++) {
    if (args[i] === "--target" && args[i + 1]) {
      target = args[++i] as InstallTarget;
    } else if (args[i] === "--filter" && args[i + 1]) {
      filter = args[++i].split(",").map((s) => s.trim());
    } else if (args[i] === "--dry-run") {
      dryRun = true;
    }
  }

  return { command, target, filter, dryRun };
}

function runInstallAgents(target: InstallTarget, filter?: string[], dryRun?: boolean): void {
  if (dryRun) {
    console.log(`[dry-run] Would install agents to: ${target}`);
    if (filter) {
      console.log(`[dry-run] Filter: ${filter.join(", ")}`);
    }
    console.log("[dry-run] No files written.");
    return;
  }

  const results = installAgents(target, filter);

  for (const r of results) {
    console.log(`\n${r.target.toUpperCase()}`);
    console.log(`  Path: ${r.path}`);
    console.log(`  Installed: ${r.agents.length} agents`);
    if (r.errors.length > 0) {
      console.log(`  Errors:`);
      for (const e of r.errors) {
        console.log(`    - ${e}`);
      }
    }
  }

  const total = results.reduce((sum, r) => sum + r.agents.length, 0);
  console.log(`\nDone. ${total} agent(s) installed.`);
}

function runListAgents(): void {
  const status = listInstalledAgents();

  console.log("\nCOPILOT CLI");
  console.log(`  Path: ${status.copilot.path}`);
  if (status.copilot.exists && status.copilot.agents.length > 0) {
    console.log(`  Agents (${status.copilot.agents.length}):`);
    for (const a of status.copilot.agents) {
      console.log(`    - ${a}`);
    }
  } else {
    console.log("  No agents installed");
  }

  console.log("\nPI.DEV");
  console.log(`  Path: ${status.pi.path}`);
  if (status.pi.exists && status.pi.agents.length > 0) {
    console.log(`  Agents (${status.pi.agents.length}):`);
    for (const a of status.pi.agents) {
      console.log(`    - ${a}`);
    }
  } else {
    console.log("  No agents installed");
  }
}

// Main
const args = process.argv.slice(2);
const { command, target, filter, dryRun } = parseArgs(args);

switch (command) {
  case "install-agents":
    runInstallAgents(target, filter, dryRun);
    break;
  case "list-agents":
    runListAgents();
    break;
  case "help":
  case "--help":
  case "-h":
    printUsage();
    break;
  case "serve":
    // Fall through to MCP server - import dynamically to avoid loading MCP deps for CLI commands
    await import("./index.js");
    break;
  default:
    console.error(`Unknown command: ${command}`);
    printUsage();
    process.exit(1);
}
