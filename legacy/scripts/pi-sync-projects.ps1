<#
.SYNOPSIS
    Syncs CR3W project overlays into real project roots.

.DESCRIPTION
    Copies managed overlay files from configs/<project>/overlay into the mapped
    project roots listed in .local/machine.projects.json. Also copies each
    project's context.md and workspace.yaml into <project>/.pi/cr3w/ so the
    real project stays self-contained at runtime.

.PARAMETER Project
    Optional list of project keys to sync. If omitted, sync all mapped projects.

.PARAMETER WhatIf
    Show planned changes without writing files.
#>

param(
    [string[]]$Project = @(),
    [switch]$WhatIf,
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
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    $json = $Data | ConvertTo-Json -Depth 20
    Set-Content -Path $Path -Value $json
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

function Normalize-RelativePath {
    param([string]$Path)

    $normalized = $Path -replace '\\', '/'
    if ($normalized.StartsWith('./')) {
        $normalized = $normalized.Substring(2)
    }
    if ($normalized.StartsWith('/')) {
        $normalized = $normalized.Substring(1)
    }
    return $normalized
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

function Get-FileHashSafe {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return $null }
    return (Get-FileHash -Path $Path -Algorithm SHA256).Hash
}

function New-BackupRoot {
    param([string]$ProjectRoot)

    $timestamp = Get-Date -Format "yyyy-MM-ddTHH-mm-ss"
    return Join-Path $ProjectRoot ".pi/cr3w-backups/$timestamp"
}

function Backup-ExistingFile {
    param(
        [string]$SourcePath,
        [string]$ProjectRoot,
        [ref]$BackupRoot
    )

    if (-not (Test-Path $SourcePath)) { return }

    if (-not $BackupRoot.Value) {
        $BackupRoot.Value = New-BackupRoot -ProjectRoot $ProjectRoot
    }

    $relative = Get-RelativePath -BasePath $ProjectRoot -FullPath $SourcePath
    $backupPath = Join-Path $BackupRoot.Value $relative
    $backupParent = Split-Path -Parent $backupPath

    if ($WhatIf) {
        Write-Host "[WhatIf] backup $SourcePath -> $backupPath" -ForegroundColor DarkGray
        return
    }

    if ($backupParent -and -not (Test-Path $backupParent)) {
        New-Item -ItemType Directory -Path $backupParent -Force | Out-Null
    }

    Copy-Item -Path $SourcePath -Destination $backupPath -Force
}

function Sync-ManagedFile {
    param(
        [string]$SourcePath,
        [string]$DestinationPath,
        [string]$ProjectRoot,
        [ref]$BackupRoot,
        [ref]$ChangedCount
    )

    $destinationParent = Split-Path -Parent $DestinationPath
    if ($destinationParent) { Ensure-Directory -Path $destinationParent }

    $sourceHash = Get-FileHashSafe -Path $SourcePath
    $destinationHash = Get-FileHashSafe -Path $DestinationPath

    if ($sourceHash -and $sourceHash -eq $destinationHash) {
        if ($Verbose) {
            Write-Host "[Skip] $DestinationPath" -ForegroundColor DarkGray
        }
        return
    }

    if (Test-Path $DestinationPath) {
        Backup-ExistingFile -SourcePath $DestinationPath -ProjectRoot $ProjectRoot -BackupRoot $BackupRoot
    }

    if ($WhatIf) {
        Write-Host "[WhatIf] copy $SourcePath -> $DestinationPath" -ForegroundColor DarkGray
    }
    else {
        Copy-Item -Path $SourcePath -Destination $DestinationPath -Force
    }

    $ChangedCount.Value++
}

function Remove-StaleManagedFile {
    param(
        [string]$ProjectRoot,
        [string]$RelativePath,
        [ref]$BackupRoot,
        [ref]$ChangedCount
    )

    $targetPath = Join-Path $ProjectRoot $RelativePath
    if (-not (Test-Path $targetPath)) { return }

    Backup-ExistingFile -SourcePath $targetPath -ProjectRoot $ProjectRoot -BackupRoot $BackupRoot

    if ($WhatIf) {
        Write-Host "[WhatIf] remove stale $targetPath" -ForegroundColor DarkGray
    }
    else {
        Remove-Item -Path $targetPath -Force
    }

    $ChangedCount.Value++
}

function Get-OverlayFiles {
    param([string]$OverlayRoot)

    if (-not (Test-Path $OverlayRoot)) { return @() }

    return Get-ChildItem -Path $OverlayRoot -File -Recurse | ForEach-Object {
        @{
            Source = $_.FullName
            Relative = Normalize-RelativePath (Get-RelativePath -BasePath $OverlayRoot -FullPath $_.FullName)
        }
    }
}

$cr3wRoot = Split-Path -Parent $PSScriptRoot
$machineProjectsPath = Join-Path $cr3wRoot ".local/machine.projects.json"
$machineProjects = Read-JsonFile -Path $machineProjectsPath
$projectMap = @{}
if ($machineProjects.ContainsKey("projects") -and $machineProjects.projects -is [hashtable]) {
    $projectMap = $machineProjects.projects
}

if ($projectMap.Count -eq 0) {
    Write-Warning "No mapped projects found in $machineProjectsPath"
    exit 0
}

$requestedProjects = @()
if ($Project.Count -gt 0) {
    $requestedProjects = $Project
}
else {
    $requestedProjects = $projectMap.Keys | Sort-Object
}

$totalChanged = 0

foreach ($projectKey in $requestedProjects) {
    if (-not $projectMap.ContainsKey($projectKey)) {
        Write-Warning "Project '$projectKey' is not mapped in $machineProjectsPath"
        continue
    }

    $projectRoot = [string]$projectMap[$projectKey]
    $configRoot = Join-Path $cr3wRoot "configs/$projectKey"
    $overlayRoot = Join-Path $configRoot "overlay"
    $contextPath = Join-Path $configRoot "context.md"
    $workspacePath = Join-Path $configRoot "workspace.yaml"

    Write-Host ""
    Write-Host "== Sync $projectKey ==" -ForegroundColor Cyan
    Write-Host "Target: $projectRoot" -ForegroundColor DarkGray

    if (-not (Test-Path $configRoot)) {
        Write-Warning "Config root not found: $configRoot"
        continue
    }

    if (-not (Test-Path $projectRoot)) {
        Write-Warning "Project root not found: $projectRoot"
        continue
    }

    $backupRoot = $null
    $changedCount = 0
    $managedFiles = @()

    foreach ($entry in Get-OverlayFiles -OverlayRoot $overlayRoot) {
        $destinationPath = Join-Path $projectRoot $entry.Relative
        Sync-ManagedFile -SourcePath $entry.Source -DestinationPath $destinationPath -ProjectRoot $projectRoot -BackupRoot ([ref]$backupRoot) -ChangedCount ([ref]$changedCount)
        $managedFiles += $entry.Relative
    }

    if (Test-Path $contextPath) {
        $contextDestination = Join-Path $projectRoot ".pi/cr3w/context.md"
        Sync-ManagedFile -SourcePath $contextPath -DestinationPath $contextDestination -ProjectRoot $projectRoot -BackupRoot ([ref]$backupRoot) -ChangedCount ([ref]$changedCount)
        $managedFiles += ".pi/cr3w/context.md"
    }

    if (Test-Path $workspacePath) {
        $workspaceDestination = Join-Path $projectRoot ".pi/cr3w/workspace.yaml"
        Sync-ManagedFile -SourcePath $workspacePath -DestinationPath $workspaceDestination -ProjectRoot $projectRoot -BackupRoot ([ref]$backupRoot) -ChangedCount ([ref]$changedCount)
        $managedFiles += ".pi/cr3w/workspace.yaml"
    }

    $metadataPath = Join-Path $projectRoot ".pi/cr3w/project.json"
    $metadata = @{
        project = $projectKey
        cr3wRoot = $cr3wRoot
        configRoot = $configRoot
        syncedAt = (Get-Date).ToString("o")
    }
    if ($WhatIf) {
        Write-Host "[WhatIf] write $metadataPath" -ForegroundColor DarkGray
    }
    else {
        Write-JsonFile -Path $metadataPath -Data $metadata
    }
    $managedFiles += ".pi/cr3w/project.json"

    $manifestPath = Join-Path $projectRoot ".pi/cr3w.manifest.json"
    $previousManifest = Read-JsonFile -Path $manifestPath
    if ($previousManifest.ContainsKey("files") -and $previousManifest.files) {
        foreach ($oldFile in ($previousManifest.files | Sort-Object -Unique)) {
            if ($managedFiles -notcontains $oldFile) {
                Remove-StaleManagedFile -ProjectRoot $projectRoot -RelativePath $oldFile -BackupRoot ([ref]$backupRoot) -ChangedCount ([ref]$changedCount)
            }
        }
    }

    $manifest = @{
        managedBy = "cr3w"
        project = $projectKey
        cr3wRoot = $cr3wRoot
        generatedAt = (Get-Date).ToString("o")
        files = ($managedFiles | Sort-Object -Unique)
    }

    if ($WhatIf) {
        Write-Host "[WhatIf] write $manifestPath" -ForegroundColor DarkGray
    }
    else {
        Write-JsonFile -Path $manifestPath -Data $manifest
    }

    $totalChanged += $changedCount
    Write-Host "Managed files: $($managedFiles.Count)" -ForegroundColor Gray
    Write-Host "Changed files: $changedCount" -ForegroundColor Gray
    if ($backupRoot) {
        Write-Host "Backup: $backupRoot" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "Sync complete. Changed files: $totalChanged" -ForegroundColor Green
