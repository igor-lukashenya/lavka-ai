import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { readFileSync } from "node:fs";
import { listChains } from "../lib/content.js";
import { CHAINS_DIR } from "../lib/paths.js";

export function registerWorkflowResources(server: McpServer): void {
  const chains = listChains(CHAINS_DIR);

  for (const chain of chains) {
    server.registerResource(
      `workflow-${chain.name}`,
      `cr3w://workflows/${chain.name}`,
      {
        description: chain.description || `Workflow: ${chain.name}`,
        mimeType: "text/markdown",
      },
      async () => {
        let text: string;

        try {
          text = readFileSync(chain.filePath, "utf-8");
        } catch {
          text = `Workflow "${chain.name}" content not found.`;
        }

        return {
          contents: [
            {
              uri: `cr3w://workflows/${chain.name}`,
              mimeType: "text/markdown",
              text,
            },
          ],
        };
      }
    );
  }
}
