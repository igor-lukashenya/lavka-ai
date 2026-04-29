<#
.SYNOPSIS
    Generates a context prompt for GitHub Copilot CLI sessions.

.PARAMETER Project
    Project name (folder under configs/)

.PARAMETER OutputPath
    Where to write context file. If omitted, outputs to console.

.EXAMPLE
    .\copilot-cli-context.ps1 -Project nutrient-analysis
    .\copilot-cli-context.ps1 -Project brewery-management -OutputPath "context.md"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$Project,
    [string]$OutputPath = ""
)

$archonRoot = Split-Path -Parent $PSScriptRoot
$resolverScript = Join-Path (Join-Path $archonRoot "scripts") "resolve-config.ps1"

$basePath = & powershell -ExecutionPolicy Bypass -File $resolverScript -Project $Project -Property "paths.projects.$Project"
$basePath = ($basePath | Out-String).Trim()
$vaultPath = & powershell -ExecutionPolicy Bypass -File $resolverScript -Property "paths.obsidian_vault"
$vaultPath = ($vaultPath | Out-String).Trim()
$configDir = Join-Path (Join-Path $archonRoot "configs") $Project

$ctx = @"
# Copilot CLI Context: $Project

## Workspace
- Project: $Project
- Base path: $basePath
- Config: $archonRoot\configs\$Project\workspace.yaml
- Context: $archonRoot\configs\$Project\context.md
- Obsidian vault: $vaultPath

## Quick Commands

``````bash
# Resolve full config
powershell -ExecutionPolicy Bypass -File "$archonRoot\scripts\resolve-config.ps1" -Project $Project -Format json

# Scan repos
powershell -ExecutionPolicy Bypass -File "$archonRoot\scripts\scan-repos.ps1" -Project $Project

# Generate weekly report
powershell -ExecutionPolicy Bypass -File "$archonRoot\scripts\generate-weekly-report.ps1" -Project $Project
``````

## Templates

| Template | Path |
|----------|------|
| Feature investigation | ``$archonRoot\templates\feature-investigation.md`` |
| Architecture design | ``$archonRoot\templates\architecture-design.md`` |
| Jira story | ``$archonRoot\templates\jira-story.md`` |
| Jira bug | ``$archonRoot\templates\jira-bug.md`` |
| Weekly report | ``$archonRoot\templates\weekly-report.md`` |

## Instructions
1. Read the workspace config to understand repo structure
2. Read the project context for tech stack and patterns
3. Navigate repos using base path + repo path from workspace.yaml
4. Follow existing patterns in each repo
"@

if ($OutputPath) {
    $ctx | Out-File -FilePath $OutputPath -Encoding utf8
    Write-Host "Context file generated: $OutputPath" -ForegroundColor Green
} else {
    Write-Host $ctx
}
