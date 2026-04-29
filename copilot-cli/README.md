# Archon — Copilot CLI Integration

## Automatic Setup

Generate a context file for Copilot CLI sessions:

```bash
# Output to console (copy-paste into session)
powershell -ExecutionPolicy Bypass -File scripts\copilot-cli-context.ps1 -Project nutrient-analysis

# Save to file
powershell -ExecutionPolicy Bypass -File scripts\copilot-cli-context.ps1 -Project nutrient-analysis -OutputPath "C:\Cargill\copilot-context.md"
```

The generated context includes:
- Workspace paths and quick commands
- Available templates with paths
- Instructions for working with customer projects

## Manual Usage

When starting a Copilot CLI session from a project workspace:

1. **Resolve config** for project structure:
   ```
   powershell -File {archon_path}\scripts\resolve-config.ps1 -Project {project} -Format json
   ```

2. **Read workspace config**:
   ```
   Read {archon_path}\configs\{customer}\workspace.yaml
   ```

3. **Read project context**:
   ```
   Read {archon_path}\configs\{customer}\context.md
   ```

4. **Use a template**:
   ```
   Follow the template in {archon_path}\templates\feature-investigation.md
   to investigate [feature name] in [project name]
   ```

## Tips

- Run Copilot CLI from the project workspace root for cross-repo access
- Provide the workspace config path in your first message to establish context
- Use templates in `archon/templates/` for structured, consistent output
