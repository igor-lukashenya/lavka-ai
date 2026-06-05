import { readFileSync } from "node:fs";
import { dirname, resolve, join } from "node:path";
import { fileURLToPath } from "node:url";
import { existsSync } from "node:fs";

export interface AgentSource {
  filePath: string;
  fileName: string;
  rawContent: string;
  meta: Record<string, string>;
  body: string;
}

export interface TransformedAgent {
  fileName: string;
  content: string;
  name: string;
}

// Resolve the agents directory relative to this file's package root
const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

function findPackageRoot(): string {
  let dir = __dirname;
  for (let i = 0; i < 5; i++) {
    if (existsSync(join(dir, "package.json")) && existsSync(join(dir, "agents"))) {
      return dir;
    }
    dir = dirname(dir);
  }
  return resolve(__dirname, "..", "..");
}

export const AGENTS_DIR = join(findPackageRoot(), "agents");

export function parseFrontmatter(raw: string): { meta: Record<string, string>; body: string } {
  const match = raw.match(/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/);
  if (!match) {
    return { meta: {}, body: raw };
  }
  const meta: Record<string, string> = {};
  for (const line of match[1].split("\n")) {
    const colonIdx = line.indexOf(":");
    if (colonIdx > 0) {
      const key = line.slice(0, colonIdx).trim();
      const value = line.slice(colonIdx + 1).trim().replace(/^["']|["']$/g, "");
      meta[key] = value;
    }
  }
  return { meta, body: match[2] };
}

// Pi tool name -> Copilot tool name mapping
const TOOL_MAP: Record<string, string | null> = {
  read: "read",
  bash: "bash",
  grep: "grep",
  find: "glob",
  ls: null, // covered by glob/view
  write: "edit",
  edit: "edit",
  cr3w_resolve: null, // replaced by CR3W skills
};

// Pi-only frontmatter fields to strip for Copilot
const PI_ONLY_FIELDS = new Set([
  "thinking",
  "systemPromptMode",
  "inheritProjectContext",
  "inheritSkills",
  "output",
  "defaultProgress",
]);

export function parseAgentFile(filePath: string): AgentSource {
  const rawContent = readFileSync(filePath, "utf-8");
  const { meta, body } = parseFrontmatter(rawContent);
  const parts = filePath.replace(/\\/g, "/").split("/");
  const fileName = parts[parts.length - 1];
  return { filePath, fileName, rawContent, meta, body };
}

export function transformForCopilot(agent: AgentSource): TransformedAgent {
  const lines: string[] = [];
  lines.push("---");

  // name
  const name = agent.meta.name || agent.fileName.replace(/\.md$/, "").replace(/^cr3w-/, "");
  lines.push(`name: ${name}`);

  // description
  if (agent.meta.description) {
    lines.push(`description: ${agent.meta.description}`);
  }

  // model - strip provider prefix
  if (agent.meta.model) {
    const model = agent.meta.model.replace(/^[^/]+\//, "");
    lines.push(`model: ${model}`);
  }

  // tools - transform from comma-separated Pi format to YAML array
  if (agent.meta.tools) {
    const piTools = agent.meta.tools.split(",").map((t) => t.trim());
    const copilotTools: string[] = [];
    for (const tool of piTools) {
      const mapped = TOOL_MAP[tool];
      if (mapped !== undefined) {
        if (mapped !== null && !copilotTools.includes(mapped)) {
          copilotTools.push(mapped);
        }
      } else {
        // Unknown tool - pass through
        copilotTools.push(tool);
      }
    }
    lines.push(`tools:`);
    for (const t of copilotTools) {
      lines.push(`  - ${t}`);
    }
  }

  // mcp-servers - reference cr3w MCP server
  lines.push(`mcp-servers:`);
  lines.push(`  cr3w:`);
  lines.push(`    command: npx`);
  lines.push(`    args: ["-y", "@cr3w/mcp-server"]`);

  lines.push("---");
  lines.push("");

  // Body - replace cr3w_resolve references with MCP tool guidance
  let body = agent.body;
  body = body.replace(
    /\*\*Use cr3w_resolve\*\*/g,
    "**Use the cr3w MCP tools**"
  );
  body = body.replace(
    /Use cr3w_resolve/g,
    "Use the cr3w MCP tools (resolve_project_context, resolve_machine_config)"
  );
  body = body.replace(
    /cr3w_resolve with action "project"/g,
    "resolve_project_context MCP tool"
  );
  body = body.replace(
    /cr3w_resolve with action "machine"/g,
    "resolve_machine_config MCP tool"
  );

  lines.push(body);

  return {
    fileName: agent.fileName.replace(/^cr3w-/, ""),
    content: lines.join("\n"),
    name,
  };
}

export function transformForPi(agent: AgentSource): TransformedAgent {
  // Pi format is the source format - just pass through
  return {
    fileName: agent.fileName,
    content: agent.rawContent,
    name: agent.meta.name || agent.fileName.replace(/\.md$/, ""),
  };
}
