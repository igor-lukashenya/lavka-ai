# Archon — Copilot CLI Configuration

## How to use with GitHub Copilot CLI

### Skills
Copilot CLI supports custom skills that can be invoked during sessions.
Each skill in `archon/skills/` contains a README.md with the prompt and instructions.

### Workspace context
When starting a Copilot CLI session from a customer workspace:

1. Reference the archon config for project structure:
   ```
   Read C:\My Projects\archon\configs\cargill\workspace.yaml for project structure
   ```

2. Use the customer context for background:
   ```
   Read C:\My Projects\archon\configs\cargill\context.md for customer context
   ```

3. Invoke a skill by referencing its prompt:
   ```
   Follow the instructions in C:\My Projects\archon\skills\investigate-feature\README.md
   to investigate [feature name] in [project name]
   ```

### Tips
- Run Copilot CLI from the customer workspace root (e.g., `C:\Cargill`) for cross-repo access
- Provide the workspace.yaml path in your first message to establish context
- Use the prompts in `archon/prompts/` as templates — copy and fill in placeholders
