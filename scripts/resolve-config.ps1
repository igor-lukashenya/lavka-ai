<#
.SYNOPSIS
    Resolves Archon configuration by merging settings layers and project config.

.DESCRIPTION
    Merges configuration in priority order:
      1. settings.local.yaml (machine-specific, gitignored)
      2. settings.yaml (tracked defaults)
      3. Environment variables (ARCHON_*)
    Then resolves placeholders in project configs.

.PARAMETER Project
    Project name (folder under configs/). If omitted, returns global settings only.

.PARAMETER Customer
    (Deprecated) Alias for -Project for backward compatibility.

.PARAMETER Property
    Optional dot-notation property to extract (e.g., "paths.obsidian_vault").

.PARAMETER Format
    Output format: "object" (default), "json", "flat"

.EXAMPLE
    .\resolve-config.ps1
    .\resolve-config.ps1 -Project nutrient-analysis
    .\resolve-config.ps1 -Project nutrient-analysis -Property "paths.projects.nutrient-analysis"
    .\resolve-config.ps1 -Format json
#>

param(
    [string]$Project = "",
    [string]$Customer = "",
    [string]$Property = "",
    [ValidateSet("object", "json", "flat")]
    [string]$Format = "object"
)

# Backward compatibility: -Customer maps to -Project with warning
if ($Customer -and -not $Project) {
    Write-Warning "[Deprecated] -Customer is deprecated. Use -Project instead."
    $Project = $Customer
}

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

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

        if ($line -match '^\s+- (.+)$') {
            continue
        }
    }

    return $result
}

function Merge-Hashtables {
    param(
        [hashtable]$Base,
        [hashtable]$Override
    )

    $result = $Base.Clone()

    foreach ($key in $Override.Keys) {
        if ($result.ContainsKey($key) -and
            $result[$key] -is [hashtable] -and
            $Override[$key] -is [hashtable]) {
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

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

$archonRoot = Split-Path -Parent $PSScriptRoot
$settingsPath = Join-Path $archonRoot "settings.yaml"
$localPath = Join-Path $archonRoot "settings.local.yaml"

# Layer 1: Tracked defaults
$settings = Read-YamlSimple -Path $settingsPath

# Layer 2: Local overrides (highest priority)
if (Test-Path $localPath) {
    $localSettings = Read-YamlSimple -Path $localPath
    $settings = Merge-Hashtables -Base $settings -Override $localSettings
}
else {
    Write-Warning "No settings.local.yaml found. Copy settings.local.yaml.template and fill in your paths."
}

# Layer 3: Environment variable overrides
if ($env:ARCHON_VAULT_PATH) {
    if (-not $settings.paths) { $settings.paths = @{} }
    $settings.paths.obsidian_vault = $env:ARCHON_VAULT_PATH
}
if ($env:ARCHON_GIT_AUTHOR) {
    if (-not $settings.git) { $settings.git = @{} }
    $settings.git.author = $env:ARCHON_GIT_AUTHOR
}

# Add resolved metadata
$settings["_resolved"] = @{
    archon_path   = $archonRoot
    settings_file = $settingsPath
    local_file    = if (Test-Path $localPath) { $localPath } else { "(not found)" }
}

# ---------------------------------------------------------------------------
# Project resolution
# ---------------------------------------------------------------------------
if ($Project) {
    $projectConfigDir = Join-Path (Join-Path $archonRoot "configs") $Project

    if (-not (Test-Path $projectConfigDir)) {
        Write-Error "Project config not found: $projectConfigDir"
        exit 1
    }

    # Resolve project base path from settings
    $projectPath = ""
    if ($settings.paths -and $settings.paths.projects -is [hashtable]) {
        $projectPath = $settings.paths.projects[$Project]
    }

    # Environment variable fallback: ARCHON_PROJECT_NUTRIENT_ANALYSIS, etc.
    $envKey = "ARCHON_PROJECT_$($Project.ToUpper().Replace('-','_'))"
    $envVal = [System.Environment]::GetEnvironmentVariable($envKey)
    if ($envVal) { $projectPath = $envVal }

    if (-not $projectPath) {
        Write-Warning "No path configured for project '$Project'. Set it in settings.local.yaml under paths.projects"
    }

    $settings._resolved["project"] = $Project
    $settings._resolved["project_path"] = $projectPath
    $settings._resolved["config_dir"] = $projectConfigDir
    $settings._resolved["workspace_yaml"] = Join-Path $projectConfigDir "workspace.yaml"
    $settings._resolved["context_md"] = Join-Path $projectConfigDir "context.md"

    # Validate path exists
    if ($projectPath -and -not (Test-Path $projectPath)) {
        Write-Warning "Project path does not exist: $projectPath"
    }
}

# ---------------------------------------------------------------------------
# Validation warnings
# ---------------------------------------------------------------------------
if (-not $settings.paths -or -not $settings.paths.obsidian_vault) {
    Write-Warning "paths.obsidian_vault is not set. Configure it in settings.local.yaml"
}
elseif (-not (Test-Path $settings.paths.obsidian_vault)) {
    Write-Warning "Obsidian vault path does not exist: $($settings.paths.obsidian_vault)"
}

if (-not $settings.git -or -not $settings.git.author) {
    Write-Warning "git.author is not set. Weekly reports won't filter by author."
}

# ---------------------------------------------------------------------------
# Output
# ---------------------------------------------------------------------------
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
        $settings | ConvertTo-Json -Depth 5
    }
    "flat" {
        $vaultVal = $settings.paths.obsidian_vault
        $authorVal = $settings.git.author
        $res = $settings._resolved

        Write-Host ""
        Write-Host "Archon Resolved Configuration" -ForegroundColor Cyan
        Write-Host "================================" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "[Paths]" -ForegroundColor Yellow
        Write-Host "  Obsidian vault: $vaultVal" -ForegroundColor White
        if ($settings.paths.projects -is [hashtable]) {
            foreach ($p in $settings.paths.projects.Keys) {
                $pv = $settings.paths.projects[$p]
                if ($pv -and (Test-Path $pv)) { $st = '[OK]' }
                elseif ($pv) { $st = '[MISSING]' }
                else { $st = '[NOT SET]' }
                Write-Host "  Project ${p}: $pv $st" -ForegroundColor White
            }
        }
        Write-Host ""
        Write-Host "[Git]" -ForegroundColor Yellow
        Write-Host "  Author: $authorVal" -ForegroundColor White
        Write-Host ""
        Write-Host "[Resolved]" -ForegroundColor Yellow
        $archPath = $res.archon_path
        $setFile = $res.settings_file
        $locFile = $res.local_file
        Write-Host "  Archon path: $archPath" -ForegroundColor White
        Write-Host "  Settings: $setFile" -ForegroundColor White
        Write-Host "  Local: $locFile" -ForegroundColor White

        if ($Project) {
            $pPath = $res.project_path
            $cDir = $res.config_dir
            Write-Host ""
            Write-Host "[Project: $Project]" -ForegroundColor Yellow
            Write-Host "  Base path: $pPath" -ForegroundColor White
            Write-Host "  Config dir: $cDir" -ForegroundColor White
        }
        Write-Host ""
    }
    default {
        $settings
    }
}
