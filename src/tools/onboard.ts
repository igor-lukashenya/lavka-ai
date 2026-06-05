import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { existsSync, readdirSync, mkdirSync, writeFileSync, readFileSync } from "node:fs";
import { join, basename } from "node:path";
import { TEMPLATES_DIR } from "../lib/paths.js";

interface DetectedStack {
  backend?: string;
  frontend?: string;
  testing?: string;
  repos: Array<{ name: string; path: string; tech: string[]; type: string }>;
}

export function registerOnboardTools(server: McpServer): void {
  server.tool(
    "onboard_project",
    "Scan a project directory to detect its tech stack and structure. Returns detected info. If interactive is false, auto-generates .cr3w/ config with defaults. If interactive is true (default), returns questions for the AI to ask the user before calling finalize_onboard.",
    {
      path: z.string().describe("Path to the project root directory to scan"),
      interactive: z.boolean().optional().describe("If true (default), return questions instead of auto-generating. If false, write config with detected defaults."),
    },
    async ({ path, interactive = true }) => {
      if (!existsSync(path)) {
        return {
          content: [{ type: "text" as const, text: `Path "${path}" does not exist.` }],
        };
      }

      const detected = scanProjectDirectory(path);
      const projectName = basename(path);

      if (!interactive) {
        const cr3wDir = join(path, ".cr3w");
        mkdirSync(cr3wDir, { recursive: true });

        const workspace = generateWorkspaceYaml(projectName, detected);
        writeFileSync(join(cr3wDir, "workspace.yaml"), workspace, "utf-8");

        const context = `# ${projectName}\n\n## Architecture\n\nTODO: Describe the project architecture and domain knowledge here.\n`;
        writeFileSync(join(cr3wDir, "context.md"), context, "utf-8");

        return {
          content: [
            {
              type: "text" as const,
              text: JSON.stringify(
                {
                  status: "created",
                  files: [join(cr3wDir, "workspace.yaml"), join(cr3wDir, "context.md")],
                  detected,
                  note: "Config generated with detected defaults. Edit .cr3w/workspace.yaml and .cr3w/context.md to refine.",
                },
                null,
                2
              ),
            },
          ],
        };
      }

      const questions = [
        { id: "name", question: "Confirm project name", detected: projectName, type: "confirm" },
        { id: "description", question: "Short project description", type: "freeform" },
      ];

      if (detected.backend) {
        questions.push({
          id: "backend",
          question: `Detected backend: ${detected.backend}. Correct?`,
          detected: detected.backend,
          type: "confirm",
        });
      }

      if (detected.frontend) {
        questions.push({
          id: "frontend",
          question: `Detected frontend: ${detected.frontend}. Correct?`,
          detected: detected.frontend,
          type: "confirm",
        });
      }

      questions.push({
        id: "conventions",
        question: "Any special conventions to document? (branching strategy, commit format, etc.)",
        type: "freeform",
        detected: "",
      });

      return {
        content: [
          {
            type: "text" as const,
            text: JSON.stringify(
              {
                status: "interactive",
                detected,
                suggestedName: projectName,
                questions,
                instruction: "Ask the user each question, then call finalize_onboard with the collected answers.",
              },
              null,
              2
            ),
          },
        ],
      };
    }
  );

  server.tool(
    "finalize_onboard",
    "Write .cr3w/ configuration files after collecting user answers from onboard_project interactive mode.",
    {
      path: z.string().describe("Path to the project root directory"),
      name: z.string().describe("Project name"),
      description: z.string().optional().describe("Short project description"),
      stack: z
        .object({
          backend: z.string().optional(),
          frontend: z.string().optional(),
          testing: z.string().optional(),
        })
        .optional()
        .describe("Tech stack"),
      conventions: z.string().optional().describe("Project conventions to document"),
      context: z.string().optional().describe("Additional domain context for context.md"),
    },
    async ({ path, name, description, stack, conventions, context }) => {
      const cr3wDir = join(path, ".cr3w");
      mkdirSync(cr3wDir, { recursive: true });

      const detected = scanProjectDirectory(path);

      const workspace = generateWorkspaceYaml(name, detected, {
        description,
        stack,
        conventions,
      });
      writeFileSync(join(cr3wDir, "workspace.yaml"), workspace, "utf-8");

      const contextContent = [
        `# ${name}`,
        "",
        description ? `${description}` : "",
        "",
        "## Architecture",
        "",
        stack?.backend ? `- **Backend**: ${stack.backend}` : "",
        stack?.frontend ? `- **Frontend**: ${stack.frontend}` : "",
        stack?.testing ? `- **Testing**: ${stack.testing}` : "",
        "",
        conventions ? `## Conventions\n\n${conventions}` : "",
        "",
        context ? `## Domain Knowledge\n\n${context}` : "",
      ]
        .filter(Boolean)
        .join("\n");
      writeFileSync(join(cr3wDir, "context.md"), contextContent, "utf-8");

      return {
        content: [
          {
            type: "text" as const,
            text: JSON.stringify(
              {
                status: "created",
                files: [join(cr3wDir, "workspace.yaml"), join(cr3wDir, "context.md")],
                projectName: name,
                note: "Project onboarded. You can now use resolve_project_context to load this config.",
              },
              null,
              2
            ),
          },
        ],
      };
    }
  );
}

function scanProjectDirectory(path: string): DetectedStack {
  const result: DetectedStack = { repos: [] };
  const entries = readdirSync(path, { withFileTypes: true });
  const files = entries.filter((e) => e.isFile()).map((e) => e.name);
  const dirs = entries.filter((e) => e.isDirectory()).map((e) => e.name);

  if (files.some((f) => f.endsWith(".csproj") || f.endsWith(".sln"))) {
    result.backend = "dotnet";
  }
  if (files.includes("angular.json")) {
    result.frontend = "angular";
  }
  if (files.includes("package.json") && !result.frontend) {
    const pkgPath = join(path, "package.json");
    try {
      const pkg = JSON.parse(readFileSync(pkgPath, "utf-8"));
      const allDeps = { ...pkg.dependencies, ...pkg.devDependencies };
      if (allDeps.react) result.frontend = "react";
      if (allDeps.vue) result.frontend = "vue";
      if (allDeps.jest) result.testing = "jest";
      if (allDeps.vitest) result.testing = "vitest";
    } catch { /* ignore */ }
  }

  for (const dir of dirs) {
    if (dir.startsWith(".") || dir === "node_modules" || dir === "dist") continue;
    const subPath = join(path, dir);
    let subEntries: string[];
    try {
      subEntries = readdirSync(subPath).map(String);
    } catch { continue; }

    const tech: string[] = [];
    let type = "unknown";

    if (subEntries.some((f) => f.endsWith(".csproj") || f.endsWith(".sln"))) {
      tech.push(".NET");
      type = "api";
    }
    if (subEntries.includes("angular.json")) {
      tech.push("Angular");
      type = "ui";
    }
    if (subEntries.includes("package.json")) {
      const subPkgPath = join(subPath, "package.json");
      try {
        const pkg = JSON.parse(readFileSync(subPkgPath, "utf-8"));
        const allDeps = { ...pkg.dependencies, ...pkg.devDependencies };
        if (allDeps.react) { tech.push("React"); type = "ui"; }
        if (allDeps.vue) { tech.push("Vue"); type = "ui"; }
        if (allDeps.express || allDeps.fastify || allDeps.koa) { tech.push("Node.js"); type = "api"; }
      } catch { /* ignore */ }
    }

    if (tech.length > 0) {
      result.repos.push({ name: dir, path: dir, tech, type });
    }
  }

  return result;
}

function generateWorkspaceYaml(
  name: string,
  detected: DetectedStack,
  overrides?: { description?: string; stack?: { backend?: string; frontend?: string; testing?: string }; conventions?: string }
): string {
  const lines: string[] = [
    `project: "${name}"`,
    `description: "${overrides?.description || ""}"`,
    "",
    "stack:",
    `  backend: ${overrides?.stack?.backend || detected.backend || "none"}`,
    `  frontend: ${overrides?.stack?.frontend || detected.frontend || "none"}`,
    `  testing: ${overrides?.stack?.testing || detected.testing || "none"}`,
    "",
  ];

  if (detected.repos.length > 0) {
    lines.push("repos:");
    for (const repo of detected.repos) {
      lines.push(`  - name: ${repo.name}`);
      lines.push(`    path: ${repo.path}`);
      lines.push(`    tech: [${repo.tech.map((t) => `"${t}"`).join(", ")}]`);
      lines.push(`    type: ${repo.type}`);
    }
    lines.push("");
  }

  if (overrides?.conventions) {
    lines.push("conventions:");
    lines.push(`  notes: "${overrides.conventions}"`);
    lines.push("");
  }

  lines.push("task_management:");
  lines.push('  tool: "none"');

  return lines.join("\n") + "\n";
}
