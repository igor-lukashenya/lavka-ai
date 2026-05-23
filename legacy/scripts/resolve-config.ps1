<#
.SYNOPSIS
    Resolves CR3W configuration by merging tracked defaults and local overrides.

.DESCRIPTION
    Merge order, highest priority last:
      1. settings.yaml
      2. .local/user.settings.local.json
      3. .local/machine.projects.json
      4. Environment variables (CR3W_*)
#>

param(
    [string]$Project = "",
    [string]$Customer = "",
    [string]$Property = "",
    [ValidateSet("object", "json", "flat")]
    [string]$Format = "object"
)

if ($Customer -and -not $Project) {
    Write-Warning "[Deprecated] -Customer is deprecated. Use -Project instead."
    $Project = $Customer
}

function Read-YamlSimple {
    param([string]$Path)

    if (-not (Test-Path $Path)) { return @{} }

    $content = Get-Content $Path -Raw
    $result = @{}
    $currentSection = ""
    $currentSubSection = ""

    foreach ($line in ($content -split "`n")) {
        $line = $line.TrimEnd()
        if ($line -match '^\s*#' -or $line -match '^\s*$') { continue }

        if ($line -match '^(\w[\w_-]*):\s*$') {
            $currentSection = $matches[1]
            $currentSubSection = ""
            if (-not $result.ContainsKey($currentSection)) {
                $result[$currentSection] = @{}
            }
            continue
        }

        if ($line -match '^(\w[\w_-]*):\s+(.+)$') {
            $key = $matches[1]
            $value = $matches[2].Trim().Trim('"').Trim("'")
            $result[$key] = $value
            $currentSection = ""
            $currentSubSection = ""
            continue
        }

        if ($line -match '^  (\w[\w_-]*):\s*$') {
            $currentSubSection = $matches[1]
            if ($currentSection -and -not $result[$currentSection].ContainsKey($currentSubSection)) {
                $result[$currentSection][$currentSubSection] = @{}
            }
            continue
        }

        if ($line -match '^  (\w[\w_-]*):\s+(.+)$') {
            $key = $matches[1]
            $value = $matches[2].Trim().Trim('"').Trim("'")
            if ($currentSection) {
                $result[$currentSection][$key] = $value
            }
            $currentSubSection = ""
            continue
        }

        if ($line -match '^    (\w[\w_-]*):\s+(.+)$') {
            $key = $matches[1]
            $value = $matches[2].Trim().Trim('"').Trim("'")
            if ($currentSection -and $currentSubSection) {
                $result[$currentSection][$currentSubSection][$key] = $value
            }
            continue
        }
    }

    return $result
}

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

function Read-JsonSimple {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return @{} }
    $raw = Get-Content $Path -Raw
    if (-not $raw.Trim()) { return @{} }
    return ConvertTo-Hashtable (ConvertFrom-Json $raw)
}

function Merge-Hashtables {
    param(
        [hashtable]$Base,
        [hashtable]$Override
    )

    $result = @{}
    foreach ($key in $Base.Keys) { $result[$key] = $Base[$key] }

    foreach ($key in $Override.Keys) {
        if ($result.ContainsKey($key) -and $result[$key] -is [hashtable] -and $Override[$key] -is [hashtable]) {
            $result[$key] = Merge-Hashtables -Base $result[$key] -Override $Override[$key]
        }
        else {
            $result[$key] = $Override[$key]
        }
    }

    return $result
}

function Resolve-Property {
    param(
        [hashtable]$Config,
        [string]$DotPath
    )

    $current = $Config
    foreach ($part in $DotPath.Split('.')) {
        if ($current -is [hashtable] -and $current.ContainsKey($part)) {
            $current = $current[$part]
        }
        else {
            return $null
        }
    }
    return $current
}

$cr3wRoot = Split-Path -Parent $PSScriptRoot
$settingsPath = Join-Path $cr3wRoot "settings.yaml"
$userLocalJsonPath = Join-Path $cr3wRoot ".local/user.settings.local.json"
$machineProjectsPath = Join-Path $cr3wRoot ".local/machine.projects.json"

$settings = Read-YamlSimple -Path $settingsPath
$userLocalSettings = Read-JsonSimple -Path $userLocalJsonPath
$machineProjects = Read-JsonSimple -Path $machineProjectsPath

if ($userLocalSettings.Count -gt 0) {
    $settings = Merge-Hashtables -Base $settings -Override $userLocalSettings
}

if (-not $settings.ContainsKey("paths")) { $settings.paths = @{} }
if (-not ($settings.paths -is [hashtable])) { $settings.paths = @{} }
if (-not $settings.paths.ContainsKey("projects") -or -not ($settings.paths.projects -is [hashtable])) {
    $settings.paths.projects = @{}
}

if ($machineProjects.ContainsKey("projects") -and $machineProjects.projects -is [hashtable]) {
    $settings.paths.projects = Merge-Hashtables -Base $settings.paths.projects -Override $machineProjects.projects
}

if ($env:CR3W_VAULT_PATH) {
    $settings.paths.obsidian_vault = $env:CR3W_VAULT_PATH
}
if ($env:CR3W_GIT_AUTHOR) {
    if (-not $settings.ContainsKey("git") -or -not ($settings.git -is [hashtable])) {
        $settings.git = @{}
    }
    $settings.git.author = $env:CR3W_GIT_AUTHOR
}

$settings["_resolved"] = @{
    cr3w_path = $cr3wRoot
    settings_file = $settingsPath
    local_settings_file = if (Test-Path $userLocalJsonPath) { $userLocalJsonPath } else { "(not found)" }
    machine_projects_file = if (Test-Path $machineProjectsPath) { $machineProjectsPath } else { "(not found)" }
}

if ($Project) {
    $projectConfigDir = Join-Path (Join-Path $cr3wRoot "configs") $Project
    if (-not (Test-Path $projectConfigDir)) {
        Write-Error "Project config not found: $projectConfigDir"
        exit 1
    }

    $projectPath = ""
    if ($settings.paths.projects -is [hashtable] -and $settings.paths.projects.ContainsKey($Project)) {
        $projectPath = [string]$settings.paths.projects[$Project]
    }

    $envKey = "CR3W_PROJECT_$($Project.ToUpper().Replace('-','_'))"
    $envVal = [System.Environment]::GetEnvironmentVariable($envKey)
    if ($envVal) { $projectPath = $envVal }

    $settings._resolved["project"] = $Project
    $settings._resolved["project_path"] = $projectPath
    $settings._resolved["config_dir"] = $projectConfigDir
    $settings._resolved["workspace_yaml"] = Join-Path $projectConfigDir "workspace.yaml"
    $settings._resolved["context_md"] = Join-Path $projectConfigDir "context.md"
}

if ($Property) {
    $value = Resolve-Property -Config $settings -DotPath $Property
    if ($null -eq $value) {
        Write-Error "Property not found: $Property"
        exit 1
    }
    Write-Output $value
    exit 0
}

switch ($Format) {
    "json" {
        $settings | ConvertTo-Json -Depth 10
    }
    "flat" {
        Write-Host ""
        Write-Host "CR3W Resolved Configuration" -ForegroundColor Cyan
        Write-Host "=============================" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "[Paths]" -ForegroundColor Yellow
        Write-Host "  Obsidian vault: $($settings.paths.obsidian_vault)" -ForegroundColor White
        if ($settings.paths.projects -is [hashtable]) {
            foreach ($p in ($settings.paths.projects.Keys | Sort-Object)) {
                $pv = [string]$settings.paths.projects[$p]
                if ($pv -and (Test-Path $pv)) { $status = '[OK]' }
                elseif ($pv) { $status = '[MISSING]' }
                else { $status = '[NOT SET]' }
                Write-Host "  Project ${p}: $pv $status" -ForegroundColor White
            }
        }
        Write-Host ""
        Write-Host "[Git]" -ForegroundColor Yellow
        Write-Host "  Author: $($settings.git.author)" -ForegroundColor White
        Write-Host ""
        Write-Host "[Resolved]" -ForegroundColor Yellow
        Write-Host "  CR3W path: $($settings._resolved.cr3w_path)" -ForegroundColor White
        Write-Host "  Settings: $($settings._resolved.settings_file)" -ForegroundColor White
        Write-Host "  Local settings: $($settings._resolved.local_settings_file)" -ForegroundColor White
        Write-Host "  Machine projects: $($settings._resolved.machine_projects_file)" -ForegroundColor White
        if ($Project) {
            Write-Host ""
            Write-Host "[Project: $Project]" -ForegroundColor Yellow
            Write-Host "  Base path: $($settings._resolved.project_path)" -ForegroundColor White
            Write-Host "  Config dir: $($settings._resolved.config_dir)" -ForegroundColor White
        }
        Write-Host ""
    }
    default {
        $settings
    }
}
