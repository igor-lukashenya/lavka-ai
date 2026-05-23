<#
.SYNOPSIS
    Bootstraps the CR3W-managed Pi runtime on the current machine.

.DESCRIPTION
    - Ensures .local local config files exist
    - Generates ~/.pi/agent/AGENTS.md from configs/global/AGENTS.md
    - Generates ~/.pi/agent/settings.json from shared and local settings
    - Creates junctions for shared agents, chains, and skills with copy fallback
    - Optionally syncs project overlays into mapped project roots

.PARAMETER WhatIf
    Show planned changes without mutating files.

.PARAMETER NoProjectSync
    Skip syncing project overlays after global runtime setup.
#>

param(
    [switch]$WhatIf,
    [switch]$NoProjectSync,
    [switch]$Verbose
)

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

function Write-JsonFile {
    param(
        [string]$Path,
        [object]$Data
    )

    $parent = Split-Path -Parent $Path
    if ($parent -and -not (Test-Path $parent)) {
        if ($WhatIf) {
            Write-Host "[WhatIf] mkdir $parent" -ForegroundColor DarkGray
        }
        else {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
    }

    if ($WhatIf) {
        Write-Host "[WhatIf] write $Path" -ForegroundColor DarkGray
        return
    }

    $json = $Data | ConvertTo-Json -Depth 20
    Set-Content -Path $Path -Value $json
}

function Merge-Hashtables {
    param(
        [hashtable]$Base,
        [hashtable]$Override
    )

    $result = @{}
    foreach ($key in $Base.Keys) {
        $result[$key] = $Base[$key]
    }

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

function Ensure-Directory {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        if ($WhatIf) {
            Write-Host "[WhatIf] mkdir $Path" -ForegroundColor DarkGray
        }
        else {
            New-Item -ItemType Directory -Path $Path -Force | Out-Null
        }
    }
}

function Get-FileHashSafe {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return $null }
    return (Get-FileHash -Path $Path -Algorithm SHA256).Hash
}

function Get-RelativePath {
    param(
        [string]$BasePath,
        [string]$FullPath
    )

    $trimmedBase = $BasePath.TrimEnd([char[]](92, 47))
    $baseUri = New-Object System.Uri(($trimmedBase + '/'))
    $fullUri = New-Object System.Uri($FullPath)
    $relative = $baseUri.MakeRelativeUri($fullUri).ToString()
    return [System.Uri]::UnescapeDataString($relative)
}

function Backup-PathIfNeeded {
    param(
        [string]$TargetPath,
        [string]$BackupRoot,
        [string]$BaseRoot
    )

    if (-not (Test-Path $TargetPath)) { return }

    $item = Get-Item $TargetPath -Force
    $isReparsePoint = ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
    if ($isReparsePoint) {
        return
    }

    $relative = Get-RelativePath -BasePath $BaseRoot -FullPath $TargetPath
    $backupPath = Join-Path $BackupRoot $relative
    $backupParent = Split-Path -Parent $backupPath

    if ($WhatIf) {
        Write-Host "[WhatIf] backup $TargetPath -> $backupPath" -ForegroundColor DarkGray
        return
    }

    if ($backupParent -and -not (Test-Path $backupParent)) {
        New-Item -ItemType Directory -Path $backupParent -Force | Out-Null
    }

    Copy-Item -Path $TargetPath -Destination $backupPath -Recurse -Force
}

function Remove-Path {
    param([string]$TargetPath)

    if (-not (Test-Path $TargetPath)) { return }

    if ($WhatIf) {
        Write-Host "[WhatIf] remove $TargetPath" -ForegroundColor DarkGray
        return
    }

    Remove-Item -Path $TargetPath -Recurse -Force
}

function Write-ManagedTextFile {
    param(
        [string]$TargetPath,
        [string]$Content,
        [string]$BackupRoot,
        [string]$BaseRoot
    )

    $parent = Split-Path -Parent $TargetPath
    if ($parent) { Ensure-Directory -Path $parent }

    $tempPath = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString() + ".txt")
    Set-Content -Path $tempPath -Value $Content
    $existingHash = Get-FileHashSafe -Path $TargetPath
    $newHash = Get-FileHashSafe -Path $tempPath
    Remove-Item $tempPath -Force

    if ($existingHash -and $existingHash -eq $newHash) {
        if ($Verbose) { Write-Host "[Skip] $TargetPath" -ForegroundColor DarkGray }
        return
    }

    Backup-PathIfNeeded -TargetPath $TargetPath -BackupRoot $BackupRoot -BaseRoot $BaseRoot

    if ($WhatIf) {
        Write-Host "[WhatIf] write $TargetPath" -ForegroundColor DarkGray
    }
    else {
        Set-Content -Path $TargetPath -Value $Content
    }
}

function Copy-DirectoryWithFallback {
    param(
        [string]$SourceDir,
        [string]$TargetDir,
        [string]$BackupRoot,
        [string]$BaseRoot
    )

    Backup-PathIfNeeded -TargetPath $TargetDir -BackupRoot $BackupRoot -BaseRoot $BaseRoot
    Remove-Path -TargetPath $TargetDir

    if ($WhatIf) {
        Write-Host "[WhatIf] copy dir $SourceDir -> $TargetDir" -ForegroundColor DarkGray
        return "copy"
    }

    Copy-Item -Path $SourceDir -Destination $TargetDir -Recurse -Force
    return "copy"
}

function New-DirectoryLinkOrCopy {
    param(
        [string]$SourceDir,
        [string]$TargetDir,
        [string]$BackupRoot,
        [string]$BaseRoot
    )

    $parent = Split-Path -Parent $TargetDir
    if ($parent) { Ensure-Directory -Path $parent }

    $existingIsReparsePoint = $false
    if (Test-Path $TargetDir) {
        $existingItem = Get-Item $TargetDir -Force
        $existingIsReparsePoint = ($existingItem.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
    }

    if (-not $existingIsReparsePoint) {
        Backup-PathIfNeeded -TargetPath $TargetDir -BackupRoot $BackupRoot -BaseRoot $BaseRoot
    }
    Remove-Path -TargetPath $TargetDir

    if ($WhatIf) {
        Write-Host "[WhatIf] junction $TargetDir -> $SourceDir" -ForegroundColor DarkGray
        return "junction"
    }

    try {
        New-Item -ItemType Junction -Path $TargetDir -Target $SourceDir -Force | Out-Null
        return "junction"
    }
    catch {
        Write-Warning "Failed to create junction for $TargetDir. Falling back to copy. $($_.Exception.Message)"
        return Copy-DirectoryWithFallback -SourceDir $SourceDir -TargetDir $TargetDir -BackupRoot $BackupRoot -BaseRoot $BaseRoot
    }
}

$cr3wRoot = Split-Path -Parent $PSScriptRoot
$localDir = Join-Path $cr3wRoot ".local"
$globalConfigDir = Join-Path $cr3wRoot "configs/global"
$machineProjectsTemplate = Join-Path $globalConfigDir "machine.projects.template.json"
$userSettingsTemplate = Join-Path $globalConfigDir "user.settings.local.template.json"
$piSettingsTemplate = Join-Path $globalConfigDir "pi.settings.local.template.json"
$machineProjectsLocal = Join-Path $localDir "machine.projects.json"
$userSettingsLocal = Join-Path $localDir "user.settings.local.json"
$piSettingsLocal = Join-Path $localDir "pi.settings.local.json"

Ensure-Directory -Path $localDir

if (-not (Test-Path $machineProjectsLocal) -and (Test-Path $machineProjectsTemplate)) {
    if ($WhatIf) {
        Write-Host "[WhatIf] seed $machineProjectsLocal from template" -ForegroundColor DarkGray
    }
    else {
        Copy-Item -Path $machineProjectsTemplate -Destination $machineProjectsLocal -Force
    }
}

if (-not (Test-Path $userSettingsLocal) -and (Test-Path $userSettingsTemplate)) {
    if ($WhatIf) {
        Write-Host "[WhatIf] seed $userSettingsLocal from template" -ForegroundColor DarkGray
    }
    else {
        Copy-Item -Path $userSettingsTemplate -Destination $userSettingsLocal -Force
    }
}

if (-not (Test-Path $piSettingsLocal) -and (Test-Path $piSettingsTemplate)) {
    if ($WhatIf) {
        Write-Host "[WhatIf] seed $piSettingsLocal from template" -ForegroundColor DarkGray
    }
    else {
        Copy-Item -Path $piSettingsTemplate -Destination $piSettingsLocal -Force
    }
}

$piAgentRoot = Join-Path $HOME ".pi/agent"
Ensure-Directory -Path $piAgentRoot

$backupRoot = Join-Path $piAgentRoot ("cr3w-backups/" + (Get-Date -Format "yyyy-MM-ddTHH-mm-ss"))

$globalAgentsSource = Join-Path $cr3wRoot ".pi/agents"
$globalChainsSource = Join-Path $cr3wRoot ".pi/chains"
$globalSkillsSource = Join-Path $cr3wRoot ".pi/skills"
$globalPromptsSource = Join-Path $cr3wRoot ".pi/prompts"

$globalAgentsTarget = Join-Path $piAgentRoot "agents"
$globalChainsTarget = Join-Path $piAgentRoot "chains"
$globalSkillsTarget = Join-Path $piAgentRoot "skills"
$globalPromptsTarget = Join-Path $piAgentRoot "prompts"

$globalAgentsContent = Get-Content (Join-Path $globalConfigDir "AGENTS.md") -Raw
$globalSettings = Read-JsonFile -Path (Join-Path $globalConfigDir "settings.shared.json")
$piLocalSettings = Read-JsonFile -Path $piSettingsLocal
$mergedSettings = Merge-Hashtables -Base $globalSettings -Override $piLocalSettings

Write-Host ""
Write-Host "== Global Pi runtime ==" -ForegroundColor Cyan
Write-Host "CR3W root: $cr3wRoot" -ForegroundColor DarkGray
Write-Host "Pi runtime:  $piAgentRoot" -ForegroundColor DarkGray

$globalAgentsTargetFile = Join-Path $piAgentRoot "AGENTS.md"
$globalSettingsTargetFile = Join-Path $piAgentRoot "settings.json"

Write-ManagedTextFile -TargetPath $globalAgentsTargetFile -Content $globalAgentsContent -BackupRoot $backupRoot -BaseRoot $piAgentRoot
Backup-PathIfNeeded -TargetPath $globalSettingsTargetFile -BackupRoot $backupRoot -BaseRoot $piAgentRoot
Write-JsonFile -Path $globalSettingsTargetFile -Data $mergedSettings

$linkModeAgents = New-DirectoryLinkOrCopy -SourceDir $globalAgentsSource -TargetDir $globalAgentsTarget -BackupRoot $backupRoot -BaseRoot $piAgentRoot
$linkModeChains = New-DirectoryLinkOrCopy -SourceDir $globalChainsSource -TargetDir $globalChainsTarget -BackupRoot $backupRoot -BaseRoot $piAgentRoot
$linkModeSkills = New-DirectoryLinkOrCopy -SourceDir $globalSkillsSource -TargetDir $globalSkillsTarget -BackupRoot $backupRoot -BaseRoot $piAgentRoot
$linkModePrompts = New-DirectoryLinkOrCopy -SourceDir $globalPromptsSource -TargetDir $globalPromptsTarget -BackupRoot $backupRoot -BaseRoot $piAgentRoot

Write-Host "agents: $linkModeAgents" -ForegroundColor Gray
Write-Host "chains: $linkModeChains" -ForegroundColor Gray
Write-Host "skills: $linkModeSkills" -ForegroundColor Gray
Write-Host "prompts: $linkModePrompts" -ForegroundColor Gray
if ((Test-Path $backupRoot) -or $WhatIf) {
    Write-Host "backup root: $backupRoot" -ForegroundColor Gray
}

if (-not $NoProjectSync) {
    $syncScript = Join-Path $PSScriptRoot "pi-sync-projects.ps1"
    $syncParams = @{}
    if ($WhatIf) { $syncParams["WhatIf"] = $true }
    if ($Verbose) { $syncParams["Verbose"] = $true }
    & $syncScript @syncParams
}
