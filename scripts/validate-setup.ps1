<#
.SYNOPSIS
    Validates the CR3W setup on the current machine.
#>

param(
    [switch]$Verbose
)

$ErrorActionPreference = "Stop"
$cr3wRoot = Split-Path -Parent $PSScriptRoot
$errors = 0
$warnings = 0
$passed = 0

function ConvertTo-Hashtable {
    param([Parameter(ValueFromPipeline = $true)]$InputObject)

    if ($null -eq $InputObject) { return $null }

    if ($InputObject -is [System.Collections.IDictionary]) {
        $hash = @{}
        foreach ($key in $InputObject.Keys) {
            $hash[$key] = ConvertTo-Hashtable $InputObject[$key]
        }
        return $hash
    }

    if ($InputObject -is [System.Collections.IEnumerable] -and -not ($InputObject -is [string])) {
        $items = @()
        foreach ($item in $InputObject) {
            $items += ConvertTo-Hashtable $item
        }
        return ,$items
    }

    if ($InputObject -is [pscustomobject]) {
        $hash = @{}
        foreach ($property in $InputObject.PSObject.Properties) {
            $hash[$property.Name] = ConvertTo-Hashtable $property.Value
        }
        return $hash
    }

    return $InputObject
}

function Read-JsonFile {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return @{} }
    $raw = Get-Content $Path -Raw
    if (-not $raw.Trim()) { return @{} }
    return ConvertTo-Hashtable (ConvertFrom-Json $raw)
}

function Write-Check {
    param([string]$Label, [bool]$Ok, [string]$Detail = "")
    if ($Ok) {
        Write-Host "  [PASS] $Label" -ForegroundColor Green
        if ($Verbose -and $Detail) { Write-Host "         $Detail" -ForegroundColor Gray }
        $script:passed++
    }
    else {
        Write-Host "  [FAIL] $Label" -ForegroundColor Red
        if ($Detail) { Write-Host "         $Detail" -ForegroundColor Yellow }
        $script:errors++
    }
}

function Write-Warn {
    param([string]$Label, [string]$Detail = "")
    Write-Host "  [WARN] $Label" -ForegroundColor Yellow
    if ($Detail) { Write-Host "         $Detail" -ForegroundColor Gray }
    $script:warnings++
}

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host "  $('-' * $Title.Length)" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "  CR3W Setup Validation" -ForegroundColor White
Write-Host "  =======================" -ForegroundColor White
Write-Host "  Root: $cr3wRoot" -ForegroundColor Gray

$settingsYaml = Join-Path $cr3wRoot "settings.yaml"
$globalAgents = Join-Path $cr3wRoot "configs/global/AGENTS.md"
$globalSettings = Join-Path $cr3wRoot "configs/global/settings.shared.json"
$localDir = Join-Path $cr3wRoot ".local"
$machineProjectsPath = Join-Path $localDir "machine.projects.json"
$userSettingsLocalPath = Join-Path $localDir "user.settings.local.json"
$piSettingsLocalPath = Join-Path $localDir "pi.settings.local.json"
$machineProjects = Read-JsonFile -Path $machineProjectsPath
$projectMap = @{}
if ($machineProjects.ContainsKey("projects") -and $machineProjects.projects -is [hashtable]) {
    $projectMap = $machineProjects.projects
}

Write-Section "Core Files"
Write-Check "settings.yaml exists" (Test-Path $settingsYaml)
Write-Check "configs/global/AGENTS.md exists" (Test-Path $globalAgents)
Write-Check "configs/global/settings.shared.json exists" (Test-Path $globalSettings)
Write-Check "scripts/pi-bootstrap.ps1 exists" (Test-Path (Join-Path $cr3wRoot "scripts/pi-bootstrap.ps1"))
Write-Check "scripts/pi-sync-projects.ps1 exists" (Test-Path (Join-Path $cr3wRoot "scripts/pi-sync-projects.ps1"))
Write-Check "scripts/pi-doctor.ps1 exists" (Test-Path (Join-Path $cr3wRoot "scripts/pi-doctor.ps1"))

Write-Section "Local Configuration"
Write-Check ".local directory exists" (Test-Path $localDir)
Write-Check ".local/machine.projects.json exists" (Test-Path $machineProjectsPath) "Run scripts/pi-bootstrap.ps1 to seed it from the template"
Write-Check ".local/user.settings.local.json exists" (Test-Path $userSettingsLocalPath) "Run scripts/pi-bootstrap.ps1 to seed it from the template"
Write-Check ".local/pi.settings.local.json exists" (Test-Path $piSettingsLocalPath) "Optional machine-specific Pi overrides live here"

Write-Section "Shared Runtime Sources"
Write-Check ".pi/agents exists" (Test-Path (Join-Path $cr3wRoot ".pi/agents"))
Write-Check ".pi/chains exists" (Test-Path (Join-Path $cr3wRoot ".pi/chains"))
Write-Check ".pi/skills exists" (Test-Path (Join-Path $cr3wRoot ".pi/skills"))

Write-Section "Project Mappings"
if ($projectMap.Count -eq 0) {
    Write-Warn "No mapped projects found" "Add project roots to .local/machine.projects.json"
}
else {
    foreach ($projectKey in ($projectMap.Keys | Sort-Object)) {
        $projectRoot = [string]$projectMap[$projectKey]
        $configRoot = Join-Path $cr3wRoot "configs/$projectKey"
        $overlayRoot = Join-Path $configRoot "overlay"
        $workspaceYaml = Join-Path $configRoot "workspace.yaml"
        $contextMd = Join-Path $configRoot "context.md"

        Write-Check "Config exists for '$projectKey'" (Test-Path $configRoot) $configRoot
        Write-Check "Project root exists for '$projectKey'" (Test-Path $projectRoot) $projectRoot
        Write-Check "Overlay exists for '$projectKey'" (Test-Path $overlayRoot) $overlayRoot
        Write-Check "workspace.yaml exists for '$projectKey'" (Test-Path $workspaceYaml) $workspaceYaml
        Write-Check "context.md exists for '$projectKey'" (Test-Path $contextMd) $contextMd

        if ((Test-Path $workspaceYaml) -and (Test-Path $projectRoot)) {
            $workspaceContent = Get-Content $workspaceYaml -Raw
            $repoNames = @()
            $pathMatches = [regex]::Matches($workspaceContent, 'path:\s+([^\r\n]+)')
            foreach ($match in $pathMatches) {
                $repoName = $match.Groups[1].Value.Trim()
                if ($repoName -notmatch '\{') {
                    $repoNames += $repoName
                }
            }

            if ($repoNames.Count -gt 0) {
                foreach ($repoName in $repoNames) {
                    $repoPath = Join-Path $projectRoot $repoName
                    Write-Check "Repo '$projectKey/$repoName' exists" (Test-Path $repoPath) $repoPath
                }
            }
        }
    }
}

Write-Section "Docs"
Write-Check "README.md exists" (Test-Path (Join-Path $cr3wRoot "README.md"))
Write-Check "docs/setup.md exists" (Test-Path (Join-Path $cr3wRoot "docs/setup.md"))
Write-Check "docs/agent-development.md exists" (Test-Path (Join-Path $cr3wRoot "docs/agent-development.md"))

Write-Host ""
Write-Host "  Results" -ForegroundColor White
Write-Host "  -------" -ForegroundColor White
Write-Host "  Passed:   $passed" -ForegroundColor Green
if ($warnings -gt 0) { Write-Host "  Warnings: $warnings" -ForegroundColor Yellow }
if ($errors -gt 0) { Write-Host "  Failed:   $errors" -ForegroundColor Red }
Write-Host ""
exit $errors
