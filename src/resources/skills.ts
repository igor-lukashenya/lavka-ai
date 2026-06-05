import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { readFileSync } from "node:fs";
import { listSkills } from "../lib/content.js";
import { SKILLS_DIR } from "../lib/paths.js";

export function registerSkillResources(server: McpServer): void {
  const skills = listSkills(SKILLS_DIR);

  for (const skill of skills) {
    server.registerResource(
      `skill-${skill.name}`,
      `cr3w://skills/${skill.name}`,
      {
        description: skill.description,
        mimeType: "text/markdown",
      },
      async () => {
        let text: string;

        try {
          text = readFileSync(skill.filePath, "utf-8");
        } catch {
          text = `Skill "${skill.name}" content not found.`;
        }

        return {
          contents: [
            {
              uri: `cr3w://skills/${skill.name}`,
              mimeType: "text/markdown",
              text,
            },
          ],
        };
      }
    );
  }
}
