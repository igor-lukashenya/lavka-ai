import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { loadMachineConfig, loadProjectConfig, loadProjectContext, ensureMachineConfig } from "../lib/config.js";
import { findProjectRoot, PACKAGE_ROOT, MACHINE_CONFIG_PATH } from "../lib/paths.js";

export function registerContextTools(server: McpServer): void {
  server.tool(
    "resolve_project_context",
    "Get the current project's configuration including tech stack, repos, domain knowledge, and conventions. Searches up from the given path for a .cr3w/ directory.",
    { path: z.string().optional().describe("Path to start searching from (defaults to server CWD)") },
    async ({ path }) => {
      const startPath = path || process.cwd();
      const projectRoot = findProjectRoot(startPath);

      if (!projectRoot) {
        return {
          content: [
            {
              type: "text" as const,
              text: `No .cr3w/ configuration found searching up from "${startPath}". Run onboard_project to set up this project.`,
            },
          ],
        };
      }

      const projectConfig = loadProjectConfig(projectRoot);
      const contextMd = loadProjectContext(projectRoot);
      const machineConfig = loadMachineConfig();

      const result = {
        projectRoot,
        config: projectConfig,
        context: contextMd,
        machine: {
          gitAuthor: machineConfig.gitAuthor,
          obsidianVault: machineConfig.obsidianVault,
        },
        cr3wPackageRoot: PACKAGE_ROOT,
      };

      return {
        content: [{ type: "text" as const, text: JSON.stringify(result, null, 2) }],
      };
    }
  );

  server.tool(
    "resolve_machine_config",
    "Get machine-level CR3W settings (Obsidian vault path, git author, registered projects). Settings come from ~/.cr3w/config.json with environment variable overrides.",
    {},
    async () => {
      const { created, path: configPath } = ensureMachineConfig();
      const config = loadMachineConfig();

      const result: Record<string, unknown> = {
        configPath,
        created,
        ...config,
      };
      if (created) {
        result._note = "Config file was just created with defaults. Please edit it to set your gitAuthor and project paths.";
      }

      return {
        content: [{ type: "text" as const, text: JSON.stringify(result, null, 2) }],
      };
    }
  );
}
