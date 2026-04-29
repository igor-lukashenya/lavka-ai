<#
.SYNOPSIS
    Analyzes changed files between git refs with file type categorization.

.DESCRIPTION
    Runs git diff between two refs (branches, tags, commits) and returns
    changed files categorized by type and path pattern.

.PARAMETER RepoPath
    Path to the git repository.

.PARAMETER BaseRef
    Base reference (branch, tag, commit). Default: main or master.

.PARAMETER CompareRef
    Compare reference (branch, tag, commit).

.PARAMETER LastN
    Alternative to BaseRef/CompareRef: analyze last N commits. Overrides refs.

.PARAMETER Format
    Output format: "text" (default) or "json"

.EXAMPLE
    .\get-git-diff-files.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API" -BaseRef "main" -CompareRef "feature/bulk-import"
    .\get-git-diff-files.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API" -LastN 5
    .\get-git-diff-files.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API" -BaseRef "1.172.4" -CompareRef "1.172.5" -Format json
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath,

    [string]$BaseRef = "",
    [string]$CompareRef = "",

    [int]$LastN = 0,

    [ValidateSet("text", "json")]
    [string]$Format = "text"
)

if (-not (Test-Path $RepoPath)) {
    Write-Error "Repository path not found: $RepoPath"
    exit 1
}

if (-not (Test-Path (Join-Path $RepoPath ".git"))) {
    Write-Error "Not a git repository: $RepoPath"
    exit 1
}

Push-Location $RepoPath

# Determine the diff range
$diffRange = ""
if ($LastN -gt 0) {
    $diffRange = "HEAD~$LastN..HEAD"
} elseif ($BaseRef -and $CompareRef) {
    $diffRange = "$BaseRef..$CompareRef"
} elseif ($CompareRef) {
    # Auto-detect default branch
    $defaultBranch = & git symbolic-ref refs/remotes/origin/HEAD 2>$null
    if ($defaultBranch) {
        $defaultBranch = ($defaultBranch | Out-String).Trim() -replace 'refs/remotes/origin/', ''
    } else {
        # Fallback: check if main or master exists
        $hasMain = & git rev-parse --verify main 2>$null
        $hasMaster = & git rev-parse --verify master 2>$null
        if ($hasMain) { $defaultBranch = "main" }
        elseif ($hasMaster) { $defaultBranch = "master" }
        else { $defaultBranch = "HEAD~10" }
    }
    $diffRange = "$defaultBranch..$CompareRef"
} else {
    Pop-Location
    Write-Error "Specify -BaseRef and -CompareRef, or -CompareRef alone (auto-detects base), or -LastN"
    exit 1
}

# Get changed files
$nameOnly = & git diff --name-only $diffRange 2>$null
$diffStat = & git diff --stat $diffRange 2>$null

Pop-Location

$repoName = Split-Path $RepoPath -Leaf

# Categorize files
$categories = @{
    controllers  = @()
    commands     = @()
    queries      = @()
    handlers     = @()
    migrations   = @()
    services_cs  = @()
    models       = @()
    tests_cs     = @()
    other_cs     = @()
    components   = @()
    services_ts  = @()
    modules      = @()
    tests_ts     = @()
    other_ts     = @()
    react        = @()
    bicep        = @()
    config       = @()
    deps         = @()
    sql          = @()
    other        = @()
}

$fileList = @()

foreach ($file in $nameOnly) {
    if (-not $file) { continue }
    $file = $file.Trim()
    if (-not $file) { continue }

    $ext = [System.IO.Path]::GetExtension($file).ToLower()
    $pathLower = $file.ToLower().Replace('\', '/')

    $category = "other"
    $subType = ""

    switch ($ext) {
        ".cs" {
            if ($pathLower -match 'controller') { $category = "controllers"; $subType = "API Controller" }
            elseif ($pathLower -match 'command') { $category = "commands"; $subType = "CQRS Command" }
            elseif ($pathLower -match 'quer') { $category = "queries"; $subType = "CQRS Query" }
            elseif ($pathLower -match 'handler') { $category = "handlers"; $subType = "CQRS Handler" }
            elseif ($pathLower -match 'migration') { $category = "migrations"; $subType = "EF Migration" }
            elseif ($pathLower -match 'test|spec') { $category = "tests_cs"; $subType = ".NET Test" }
            elseif ($pathLower -match 'service|repository') { $category = "services_cs"; $subType = ".NET Service" }
            elseif ($pathLower -match 'model|entity|dto') { $category = "models"; $subType = "Data Model" }
            else { $category = "other_cs"; $subType = ".NET Source" }
        }
        ".ts" {
            if ($pathLower -match 'component') { $category = "components"; $subType = "Angular Component" }
            elseif ($pathLower -match 'service') { $category = "services_ts"; $subType = "Angular Service" }
            elseif ($pathLower -match 'module') { $category = "modules"; $subType = "Angular Module" }
            elseif ($pathLower -match 'spec|test') { $category = "tests_ts"; $subType = "TS Test" }
            else { $category = "other_ts"; $subType = "TypeScript" }
        }
        { $_ -in ".tsx", ".jsx" } {
            $category = "react"
            $subType = if ($pathLower -match 'test|spec') { "React Test" } else { "React Component" }
        }
        ".bicep" { $category = "bicep"; $subType = "Infrastructure" }
        ".sql" { $category = "sql"; $subType = "SQL Script" }
        ".csproj" { $category = "deps"; $subType = "NuGet Dependencies" }
        ".json" {
            if ($pathLower -match 'package\.json') { $category = "deps"; $subType = "NPM Dependencies" }
            else { $category = "config"; $subType = "Config" }
        }
        ".yaml" { $category = "config"; $subType = "Config" }
        ".yml" { $category = "config"; $subType = "Config" }
        default { $category = "other"; $subType = $ext }
    }

    $entry = @{
        file     = $file
        ext      = $ext
        category = $category
        subType  = $subType
    }

    $fileList += $entry
    $categories[$category] += $file
}

# Parse stats from diffStat (last line has summary)
$added = 0
$removed = 0
$statSummary = ""
if ($diffStat) {
    $lastLine = ($diffStat | Select-Object -Last 1) | Out-String
    $statSummary = $lastLine.Trim()
    if ($lastLine -match '(\d+) insertion') { $added = [int]$matches[1] }
    if ($lastLine -match '(\d+) deletion') { $removed = [int]$matches[1] }
}

# Build summary by type
$typeSummary = @{}
foreach ($f in $fileList) {
    $st = $f.subType
    if (-not $typeSummary.ContainsKey($st)) { $typeSummary[$st] = 0 }
    $typeSummary[$st]++
}

$result = @{
    repo         = $repoName
    range        = $diffRange
    total_files  = $fileList.Count
    lines_added  = $added
    lines_removed = $removed
    stat_summary = $statSummary
    files        = $fileList
    type_summary = $typeSummary
    has_controllers = ($categories.controllers.Count -gt 0)
    has_cqrs       = (($categories.commands.Count + $categories.queries.Count + $categories.handlers.Count) -gt 0)
    has_migrations = ($categories.migrations.Count -gt 0)
    has_angular    = (($categories.components.Count + $categories.services_ts.Count + $categories.modules.Count) -gt 0)
    has_react      = ($categories.react.Count -gt 0)
    has_bicep      = ($categories.bicep.Count -gt 0)
    has_deps       = ($categories.deps.Count -gt 0)
    has_tests      = (($categories.tests_cs.Count + $categories.tests_ts.Count) -gt 0)
}

switch ($Format) {
    "json" {
        $result | ConvertTo-Json -Depth 4
    }
    "text" {
        Write-Host "  $repoName ($diffRange)" -ForegroundColor White
        Write-Host "  $($fileList.Count) files changed, +$added / -$removed lines" -ForegroundColor Gray

        foreach ($st in ($typeSummary.Keys | Sort-Object)) {
            $count = $typeSummary[$st]
            Write-Host "    $st : $count" -ForegroundColor Cyan
        }

        Write-Host ""
        foreach ($f in $fileList) {
            Write-Host "    [$($f.subType)] $($f.file)" -ForegroundColor Gray
        }
    }
}
