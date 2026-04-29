<#
.SYNOPSIS
    Generates a CLAUDE.md context file for a project workspace.

.PARAMETER Project
    Project name (folder under configs/)

.PARAMETER OutputPath
    Where to write CLAUDE.md. Defaults to {project_path}/CLAUDE.md

.PARAMETER DryRun
    Show the generated content without writing to disk.

.EXAMPLE
    .\claude-code-context.ps1 -Project nutrient-analysis
    .\claude-code-context.ps1 -Project brewery-management -DryRun
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$Project,
    [string]$OutputPath = "",
    [switch]$DryRun
)

$archonRoot = Split-Path -Parent $PSScriptRoot
$resolverScript = Join-Path (Join-Path $archonRoot "scripts") "resolve-config.ps1"

# Resolve paths
$basePath = & powershell -ExecutionPolicy Bypass -File $resolverScript -Project $Project -Property "paths.projects.$Project"
$basePath = ($basePath | Out-String).Trim()
$vaultPath = & powershell -ExecutionPolicy Bypass -File $resolverScript -Property "paths.obsidian_vault"
$vaultPath = ($vaultPath | Out-String).Trim()
$configDir = Join-Path (Join-Path $archonRoot "configs") $Project

if (-not $basePath) {
    Write-Error "No path configured for project '$Project'"
    exit 1
}

# Read customer context for tech stack info
$contextFile = Join-Path $configDir "context.md"
$contextContent = ""
if (Test-Path $contextFile) {
    $contextContent = Get-Content $contextFile -Raw
}

# Extract tech stack and key patterns
$techStack = ""
$keyPatterns = @()
if ($contextContent -match '## Tech Stack\s*\n([\s\S]*?)(?=\n##|\z)') {
    $techStack = $matches[1].Trim()
}
if ($contextContent -match '## Key Patterns\s*\n([\s\S]*?)(?=\n##|\z)') {
    $patternsBlock = $matches[1].Trim()
    foreach ($line in ($patternsBlock -split "`n")) {
        $line = $line.Trim()
        if ($line -match '^-\s+(.+)') {
            $keyPatterns += $matches[1]
        }
    }
}

# Read workspace.yaml for customer name
$workspaceFile = Join-Path $configDir "workspace.yaml"
$customerName = ""
if (Test-Path $workspaceFile) {
    $wsContent = Get-Content $workspaceFile -Raw
    if ($wsContent -match 'customer:\s*"([^"]*)"') {
        $customerName = $matches[1]
    }
}

$claudeMd = @"
# $Project - Claude Code Instructions

## Project
- **Project**: $Project
"@

if ($customerName) {
    $claudeMd += "`n- **Customer**: $customerName"
}

$claudeMd += @"

- **Base path**: $basePath

### Archon Integration
- **Workspace config**: ``$archonRoot\configs\$Project\workspace.yaml``
- **Project context**: ``$archonRoot\configs\$Project\context.md``

To get full resolved config:
``````bash
powershell -ExecutionPolicy Bypass -File "$archonRoot\scripts\resolve-config.ps1" -Project $Project -Format json
``````

"@

if ($techStack) {
    $claudeMd += "## Tech Stack`n$techStack`n`n"
}

if ($keyPatterns.Count -gt 0) {
    $claudeMd += "## Key Patterns`n"
    foreach ($p in $keyPatterns) {
        $claudeMd += "- $p`n"
    }
    $claudeMd += "`n"
}

$claudeMd += @"
## Available Agents (via Pi)
- ``/run investigator "investigate [feature]. Project: $Project"``
- ``/run designer "design [feature]. Project: $Project"``
- ``/run jira-writer "[story|bug]: [description]. Project: $Project"``
- ``/run daily-log "Project: $Project, today, scope: me"``
- ``/run weekly-status "Project: $Project, this week"``
- ``/run reporter "weekly report for $Project"``

## Workflows
- ``/run-chain daily-standup -- all projects, today``
- ``/run-chain end-of-week -- all projects, this week``
- ``/run-chain investigate-and-plan -- [feature], project: $Project``
- ``/run-chain weekly-report -- $Project``

## Templates
- Feature investigation: ``$archonRoot\templates\feature-investigation.md``
- Architecture design: ``$archonRoot\templates\architecture-design.md``
- Jira story/bug: ``$archonRoot\templates\jira-story.md``, ``$archonRoot\templates\jira-bug.md``
- Weekly report: ``$archonRoot\templates\weekly-report.md``
"@

if ($DryRun) {
    Write-Host $claudeMd
} else {
    if (-not $OutputPath) {
        $OutputPath = Join-Path $basePath "CLAUDE.md"
    }
    $claudeMd | Out-File -FilePath $OutputPath -Encoding utf8
    Write-Host "CLAUDE.md generated: $OutputPath" -ForegroundColor Green
}
