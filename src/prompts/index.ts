import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";

function createPromptResponse(text: string) {
  return {
    messages: [
      {
        role: "user" as const,
        content: {
          type: "text" as const,
          text,
        },
      },
    ],
  };
}

export function registerPrompts(server: McpServer): void {
  server.registerPrompt(
    "implement",
    {
      description:
        "Implement a feature using the full workflow (research, plan, implement, test, validate)",
      argsSchema: {
        feature: z.string().describe("Feature description"),
      },
    },
    ({ feature }) => {
      return createPromptResponse(
        `Implement this feature using the CR3W implement workflow:\n\n${feature}\n\nCall get_workflow("feature-implementation") to get the step-by-step process, then execute each step.`
      );
    }
  );

  server.registerPrompt(
    "fix-bug",
    {
      description: "Investigate and fix a bug using the CR3W bug-fix workflow",
      argsSchema: {
        description: z.string().describe("Bug description"),
      },
    },
    ({ description }) => {
      return createPromptResponse(
        `Fix this bug using the CR3W bug-fix workflow:\n\n${description}\n\nCall get_workflow("bug-fix") to get the investigation and fix process, then execute each step.`
      );
    }
  );

  server.registerPrompt(
    "ticket",
    {
      description: "Write a work item ticket (story, bug, task)",
      argsSchema: {
        description: z.string().describe("What the ticket should cover"),
      },
    },
    ({ description }) => {
      return createPromptResponse(
        `Create a ticket for:\n\n${description}\n\nCall get_workflow("investigate-and-ticket") for the process, or call get_agent_instructions("ticket-writer") for ticket formatting guidelines. Use resolve_project_context() to understand the project context.`
      );
    }
  );

  server.registerPrompt(
    "weekly-report",
    {
      description: "Generate a weekly engineering report",
      argsSchema: {
        project: z.string().optional().describe("Project name (optional)"),
      },
    },
    ({ project }) => {
      const projectNote = project ? ` for project "${project}"` : "";

      return createPromptResponse(
        `Generate a weekly engineering report${projectNote}.\n\nCall get_workflow("weekly-report") for the process. Use resolve_project_context() to find repos and git author, then scan git logs for the past week.`
      );
    }
  );

  server.registerPrompt(
    "investigate",
    {
      description: "Deep technical investigation of a topic",
      argsSchema: {
        topic: z.string().describe("Topic to investigate"),
      },
    },
    ({ topic }) => {
      return createPromptResponse(
        `Investigate this topic:\n\n${topic}\n\nCall get_workflow("investigate-and-plan") for a structured investigation process, or use get_agent_instructions("investigator") for investigation guidelines.`
      );
    }
  );
}
