<#
.SYNOPSIS
    Reports the state of the CR3W-managed Pi runtime.
#>

param()

$ErrorActionPreference = "Stop"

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

function Get-PathMode {
    param([string]$Path)

    if (-not (Test-Path $Path)) { return "missing" }
    $item = Get-Item $Path -Force
    $isReparsePoint = ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
    if ($isReparsePoint) { return "link" }
    if ($item.PSIsContainer) { return "dir" }
    return "file"
}

function Write-Check {
    param(
        [string]$Label,
        [bool]$Ok,
        [string]$Detail = ""
    )

    if ($Ok) {
        Write-Host "[PASS] $Label" -ForegroundColor Green
    }
    else {
        Write-Host "[FAIL] $Label" -ForegroundColor Red
    }

    if ($Detail) {
        Write-Host "       $Detail" -ForegroundColor DarkGray
    }
}

$cr3wRoot = Split-Path -Parent $PSScriptRoot
$localDir = Join-Path $cr3wRoot ".local"
$piAgentRoot = Join-Path $HOME ".pi/agent"
$machineProjectsPath = Join-Path $localDir "machine.projects.json"
$userSettingsLocalPath = Join-Path $localDir "user.settings.local.json"
$piSettingsLocalPath = Join-Path $localDir "pi.settings.local.json"
$machineProjects = Read-JsonFile -Path $machineProjectsPath
$projectMap = @{}
if ($machineProjects.ContainsKey("projects") -and $machineProjects.projects -is [hashtable]) {
    $projectMap = $machineProjects.projects
}

Write-Host ""
Write-Host "CR3W Pi Doctor" -ForegroundColor White
Write-Host "================" -ForegroundColor White
Write-Host "CR3W root: $cr3wRoot" -ForegroundColor DarkGray
Write-Host "Pi runtime:  $piAgentRoot" -ForegroundColor DarkGray

Write-Host ""
Write-Host "Global source-of-truth" -ForegroundColor Cyan
Write-Host "----------------------" -ForegroundColor Cyan
Write-Check "configs/global/AGENTS.md" (Test-Path (Join-Path $cr3wRoot "configs/global/AGENTS.md"))
Write-Check "configs/global/settings.shared.json" (Test-Path (Join-Path $cr3wRoot "configs/global/settings.shared.json"))
Write-Check ".pi/agents exists" (Test-Path (Join-Path $cr3wRoot ".pi/agents"))
Write-Check ".pi/chains exists" (Test-Path (Join-Path $cr3wRoot ".pi/chains"))
Write-Check ".pi/skills exists" (Test-Path (Join-Path $cr3wRoot ".pi/skills"))

Write-Host ""
Write-Host "Local config" -ForegroundColor Cyan
Write-Host "------------" -ForegroundColor Cyan
Write-Check ".local/machine.projects.json" (Test-Path $machineProjectsPath) $machineProjectsPath
Write-Check ".local/user.settings.local.json" (Test-Path $userSettingsLocalPath) $userSettingsLocalPath
Write-Check ".local/pi.settings.local.json" (Test-Path $piSettingsLocalPath) $piSettingsLocalPath
if ($projectMap.Count -gt 0) {
    Write-Host "Mapped projects:" -ForegroundColor Gray
    foreach ($key in ($projectMap.Keys | Sort-Object)) {
        Write-Host "  - $key -> $($projectMap[$key])" -ForegroundColor DarkGray
    }
}

Write-Host ""
Write-Host "Global runtime" -ForegroundColor Cyan
Write-Host "--------------" -ForegroundColor Cyan
Write-Check "~/.pi/agent/AGENTS.md" (Test-Path (Join-Path $piAgentRoot "AGENTS.md"))
Write-Check "~/.pi/agent/settings.json" (Test-Path (Join-Path $piAgentRoot "settings.json"))
Write-Check "~/.pi/agent/agents" (Test-Path (Join-Path $piAgentRoot "agents")) (Get-PathMode (Join-Path $piAgentRoot "agents"))
Write-Check "~/.pi/agent/chains" (Test-Path (Join-Path $piAgentRoot "chains")) (Get-PathMode (Join-Path $piAgentRoot "chains"))
Write-Check "~/.pi/agent/skills" (Test-Path (Join-Path $piAgentRoot "skills")) (Get-PathMode (Join-Path $piAgentRoot "skills"))
Write-Check "~/.pi/agent/prompts" (Test-Path (Join-Path $piAgentRoot "prompts")) (Get-PathMode (Join-Path $piAgentRoot "prompts"))

Write-Host ""
Write-Host "Project overlays" -ForegroundColor Cyan
Write-Host "----------------" -ForegroundColor Cyan
if ($projectMap.Count -eq 0) {
    Write-Host "No mapped projects." -ForegroundColor Yellow
}
else {
    foreach ($projectKey in ($projectMap.Keys | Sort-Object)) {
        $projectRoot = [string]$projectMap[$projectKey]
        $manifestPath = Join-Path $projectRoot ".pi/cr3w.manifest.json"
        $contextPath = Join-Path $projectRoot ".pi/cr3w/context.md"
        $workspacePath = Join-Path $projectRoot ".pi/cr3w/workspace.yaml"

        Write-Host ""
        Write-Host $projectKey -ForegroundColor White
        Write-Check "project root" (Test-Path $projectRoot) $projectRoot
        Write-Check "manifest" (Test-Path $manifestPath) $manifestPath
        Write-Check "context copy" (Test-Path $contextPath) $contextPath
        Write-Check "workspace copy" (Test-Path $workspacePath) $workspacePath
    }
}

Write-Host ""
Write-Host "Recommended workflow" -ForegroundColor Cyan
Write-Host "--------------------" -ForegroundColor Cyan
Write-Host "1. Edit shared crew in cr3w/.pi" -ForegroundColor Gray
Write-Host "2. Edit project overrides in configs/<project>/overlay" -ForegroundColor Gray
Write-Host "3. Run scripts/pi-bootstrap.ps1 after shared changes" -ForegroundColor Gray
Write-Host "4. Run scripts/pi-sync-projects.ps1 after overlay changes" -ForegroundColor Gray
Write-Host "5. Launch pi from the real project root" -ForegroundColor Gray
Write-Host ""
