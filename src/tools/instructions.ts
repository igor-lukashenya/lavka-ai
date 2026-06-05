import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { listSkills, listChains } from "../lib/content.js";
import { SKILLS_DIR, CHAINS_DIR } from "../lib/paths.js";

export function registerInstructionsTool(server: McpServer): void {
  server.tool(
    "generate_instructions",
    "Generate an instruction file that tells an AI tool about available CR3W workflows and skills. Output can be copied to the tool's instruction file location.",
    { target: z.enum(["copilot", "claude", "generic"]).describe("Target AI tool format") },
    async ({ target }) => {
      const skills = listSkills(SKILLS_DIR);
      const workflows = listChains(CHAINS_DIR);

      const skillsList = skills.map((s) => `- ${s.name}: ${s.description}`).join("\n");
      const workflowsList = workflows
        .map((w) => `- "${w.name}" - call get_workflow("${w.name}")`)
        .join("\n");

      let content: string;

      switch (target) {
        case "copilot":
          content = generateCopilotInstructions(skillsList, workflowsList);
          break;
        case "claude":
          content = generateClaudeInstructions(skillsList, workflowsList);
          break;
        case "generic":
        default:
          content = generateGenericInstructions(skillsList, workflowsList);
          break;
      }

      const locationHint =
        target === "copilot"
          ? "Save to: ~/.copilot/copilot-instructions.md (global) or .github/copilot-instructions.md (per-project)"
          : target === "claude"
            ? "Save to: CLAUDE.md in your project root"
            : "Save to your AI tool's instruction file location";

      return {
        content: [
          {
            type: "text" as const,
            text: `${locationHint}\n\n---\n\n${content}`,
          },
        ],
      };
    }
  );
}

function generateCopilotInstructions(skillsList: string, workflowsList: string): string {
  return `# CR3W Toolkit

You have access to the CR3W MCP server which provides development workflows, skills, and project context.

## Workflow triggers:

When the user asks to perform one of these tasks, call the corresponding get_workflow tool:

${workflowsList}

## Available skills (load from MCP resources when the task matches):

${skillsList}

## Project context:

Call resolve_project_context() to get the current project's tech stack, repos, and domain knowledge before starting implementation work.

## Usage:

1. For workflows: call get_workflow with the workflow name, then follow the returned steps
2. For skills: read the corresponding MCP resource (cr3w://skills/{name}) when the task matches
3. For project info: call resolve_project_context() at the start of implementation tasks
`;
}

function generateClaudeInstructions(skillsList: string, workflowsList: string): string {
  return `# CR3W Toolkit (MCP)

This project uses the CR3W MCP server for development workflows and skills.

## Available workflows:

${workflowsList}

## Available skills:

${skillsList}

## Usage:

- Call get_workflow("name") to get step-by-step instructions for a workflow
- Read MCP resources (cr3w://skills/{name}) for implementation patterns
- Call resolve_project_context() for project-specific config and domain knowledge
`;
}

function generateGenericInstructions(skillsList: string, workflowsList: string): string {
  return `# CR3W Development Toolkit

Available via MCP server. Provides workflows, skills, and project context.

## Workflows:

${workflowsList}

## Skills:

${skillsList}

## Key tools:

- get_workflow(name) - Get workflow steps with agent instructions
- get_agent_instructions(name) - Get specific agent instructions
- list_available(type) - List skills/workflows/agents
- resolve_project_context(path?) - Get project config and domain context
- resolve_machine_config() - Get machine-level settings
- doctor(path?) - Validate setup health
- onboard_project(path) - Set up CR3W for a new project
`;
}
