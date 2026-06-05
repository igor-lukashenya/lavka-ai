import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { registerWorkflowTools } from "./tools/workflow.js";
import { registerContextTools } from "./tools/context.js";
import { registerOnboardTools } from "./tools/onboard.js";
import { registerDoctorTool } from "./tools/doctor.js";
import { registerInstructionsTool } from "./tools/instructions.js";
import { registerAgentTools } from "./tools/agents.js";
import { registerSkillResources } from "./resources/skills.js";
import { registerAgentResources } from "./resources/agents.js";
import { registerWorkflowResources } from "./resources/workflows.js";
import { registerPrompts } from "./prompts/index.js";

const server = new McpServer({
  name: "cr3w",
  version: "2.0.0",
});

// Register tools
registerWorkflowTools(server);
registerContextTools(server);
registerOnboardTools(server);
registerDoctorTool(server);
registerInstructionsTool(server);
registerAgentTools(server);

// Register resources
registerSkillResources(server);
registerAgentResources(server);
registerWorkflowResources(server);

// Register prompts
registerPrompts(server);

// Start stdio transport
const transport = new StdioServerTransport();
await server.connect(transport);
