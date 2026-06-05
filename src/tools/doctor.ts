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

      // Check 6: Package version
      const pkgPath = join(PACKAGE_ROOT, "package.json");
      if (existsSync(pkgPath)) {
        try {
          const pkg = JSON.parse(readFileSync(pkgPath, "utf-8"));
          checks.push({ name: "version", status: "ok", message: `v${pkg.version}` });
        } catch {
          checks.push({ name: "version", status: "error", message: "Cannot parse package.json" });
        }
      } else {
        checks.push({ name: "version", status: "error", message: "Cannot find package.json" });
      }

      const hasErrors = checks.some((c) => c.status === "error");
      const hasWarnings = checks.some((c) => c.status === "warning");
      const status = hasErrors ? "errors" : hasWarnings ? "warnings" : "healthy";

      return {
        content: [
          {
            type: "text" as const,
            text: JSON.stringify({ status, checks }, null, 2),
          },
        ],
      };
    }
  );
}
