import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { readFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import {
  listSkills,
  listAgents,
  listChains,
  parseFrontmatter,
  type ContentItem,
} from "../lib/content.js";
import { SKILLS_DIR, AGENTS_DIR, CHAINS_DIR } from "../lib/paths.js";

export function registerWorkflowTools(server: McpServer): void {
  const registerTool = server.tool.bind(server) as (...args: unknown[]) => unknown;

  registerTool(
    "get_workflow",
    "Get a workflow/chain definition with step-by-step instructions. Returns the chain steps, each referencing an agent with its role and instructions.",
    {
      name: z
        .string()
        .describe("Workflow name (e.g. 'feature-implementation', 'bug-fix', 'weekly-report')"),
    },
    async ({ name }: { name: string }) => {
      const candidates = [
        join(CHAINS_DIR, `${name}.chain.md`),
        join(CHAINS_DIR, `${name.replace(/^cr3w-/, "")}.chain.md`),
      ];

      let chainPath: string | null = null;
      for (const candidate of candidates) {
        if (existsSync(candidate)) {
          chainPath = candidate;
          break;
        }
      }

      if (!chainPath) {
        const available = listChains(CHAINS_DIR).map((c) => c.name);
        return {
          content: [
            {
              type: "text" as const,
              text: `Workflow "${name}" not found. Available workflows:\n${available.map((n) => `- ${n}`).join("\n")}`,
            },
          ],
        };
      }

      const raw = readFileSync(chainPath, "utf-8");
      const { meta, body } = parseFrontmatter(raw);
      const steps = parseChainSteps(body);

      const enrichedSteps = steps.map((step, idx) => {
        const agentFile = join(AGENTS_DIR, `cr3w-${step.agent}.md`);
        let agentInstructions = "";
        if (existsSync(agentFile)) {
          agentInstructions = readFileSync(agentFile, "utf-8");
        }
        return {
          step: idx + 1,
          agent: step.agent,
          instructions: step.instructions,
          options: step.options,
          agentInstructions: agentInstructions
            ? `\n--- Agent instructions for ${step.agent} ---\n${agentInstructions}`
            : "(agent file not found)",
        };
      });

      const result = {
        name: meta.name || name,
        description: meta.description || "",
        steps: enrichedSteps,
      };

      return {
        content: [{ type: "text" as const, text: JSON.stringify(result, null, 2) }],
      };
    }
  );

  registerTool(
    "get_agent_instructions",
    "Get the full instruction set for a specific agent role. Returns the complete markdown content.",
    {
      name: z
        .string()
        .describe("Agent name (e.g. 'reporter', 'feature-planner', 'api-worker')"),
    },
    async ({ name }: { name: string }) => {
      const candidates = [
        join(AGENTS_DIR, `cr3w-${name}.md`),
        join(AGENTS_DIR, `${name}.md`),
      ];

      for (const candidate of candidates) {
        if (existsSync(candidate)) {
          const content = readFileSync(candidate, "utf-8");
          return { content: [{ type: "text" as const, text: content }] };
        }
      }

      const available = listAgents(AGENTS_DIR).map((a) => a.name);
      return {
        content: [
          {
            type: "text" as const,
            text: `Agent "${name}" not found. Available agents:\n${available.map((n) => `- ${n}`).join("\n")}`,
          },
        ],
      };
    }
  );

  registerTool(
    "list_available",
    "List all available skills, workflows, or agents with their names and descriptions.",
    { type: z.enum(["skills", "workflows", "agents"]).describe("What to list") },
    async ({ type }: { type: "skills" | "workflows" | "agents" }) => {
      let items: ContentItem[] = [];
      switch (type) {
        case "skills":
          items = listSkills(SKILLS_DIR);
          break;
        case "workflows":
          items = listChains(CHAINS_DIR);
          break;
        case "agents":
          items = listAgents(AGENTS_DIR);
          break;
      }
      const listing = items.map((i) => `- **${i.name}**: ${i.description}`).join("\n");
      return {
        content: [{ type: "text" as const, text: `Available ${type}:\n\n${listing}` }],
      };
    }
  );
}

interface ChainStep {
  agent: string;
  instructions: string;
  options: Record<string, string>;
}

function parseChainSteps(body: string): ChainStep[] {
  const steps: ChainStep[] = [];
  const sections = body.split(/^## /m).filter((s) => s.trim());

  for (const section of sections) {
    const lines = section.split("\n");
    const agentLine = lines[0].trim();
    const agent = agentLine.replace(/^cr3w-/, "");

    const options: Record<string, string> = {};
    const instructionLines: string[] = [];

    for (let i = 1; i < lines.length; i++) {
      const line = lines[i];
      const optMatch = line.match(/^(\w+)\s*:\s*(.+)$/);
      if (optMatch && instructionLines.length === 0) {
        options[optMatch[1]] = optMatch[2].trim();
      } else {
        instructionLines.push(line);
      }
    }

    steps.push({
      agent,
      instructions: instructionLines.join("\n").trim(),
      options,
    });
  }

  return steps;
}
