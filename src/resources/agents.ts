import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { readFileSync } from "node:fs";
import { listAgents } from "../lib/content.js";
import { AGENTS_DIR } from "../lib/paths.js";

export function registerAgentResources(server: McpServer): void {
  const agents = listAgents(AGENTS_DIR);

  for (const agent of agents) {
    server.registerResource(
      `agent-${agent.name}`,
      `cr3w://agents/${agent.name}`,
      {
        description: agent.description || `Agent: ${agent.name}`,
        mimeType: "text/markdown",
      },
      async () => {
        let text: string;

        try {
          text = readFileSync(agent.filePath, "utf-8");
        } catch {
          text = `Agent "${agent.name}" content not found.`;
        }

        return {
          contents: [
            {
              uri: `cr3w://agents/${agent.name}`,
              mimeType: "text/markdown",
              text,
            },
          ],
        };
      }
    );
  }
}
