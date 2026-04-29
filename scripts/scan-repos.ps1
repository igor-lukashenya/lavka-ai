<#
.SYNOPSIS
    Scans a project workspace and lists all git repositories found.

.DESCRIPTION
    Discovers all git repositories under a project base path.
    Useful for validating workspace.yaml or discovering new repos.

.PARAMETER Project
    Project name (folder under configs/). Uses settings resolver for paths.

.PARAMETER BasePath
    (Legacy) Direct base path. Use -Project instead.

.EXAMPLE
    .\scan-repos.ps1 -Project nutrient-analysis
    .\scan-repos.ps1 -Project brewery-management
    .\scan-repos.ps1 -BasePath "C:\Cargill"
#>

param(
    [string]$Project = "",
    [string]$BasePath = ""
)

$archonRoot = Split-Path -Parent $PSScriptRoot

if ($Project) {
    $resolverScript = Join-Path (Join-Path $archonRoot "scripts") "resolve-config.ps1"
    $BasePath = & powershell -ExecutionPolicy Bypass -File $resolverScript -Project $Project -Property "paths.projects.$Project"
    $BasePath = ($BasePath | Out-String).Trim()

    if (-not $BasePath) {
        Write-Error "Could not resolve base path for project: $Project"
        exit 1
    }
}

if (-not $BasePath) {
    Write-Error "Specify either -Project or -BasePath"
    Write-Host "  Example: .\scan-repos.ps1 -Project nutrient-analysis" -ForegroundColor Yellow
    Write-Host "  Example: .\scan-repos.ps1 -BasePath C:\Cargill" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path $BasePath)) {
    Write-Error "Path not found: $BasePath"
    exit 1
}

$label = if ($Project) { "$Project ($BasePath)" } else { $BasePath }
Write-Host ""
Write-Host "  Scanning for git repositories under: $label" -ForegroundColor Cyan
Write-Host ""

$repos = Get-ChildItem -Path $BasePath -Directory | Where-Object {
    Test-Path (Join-Path $_.FullName ".git")
}

if ($repos.Count -eq 0) {
    Write-Host "  No git repositories found." -ForegroundColor Yellow
    exit 0
}

Write-Host "  Found $($repos.Count) repositories:" -ForegroundColor Green
Write-Host ""

foreach ($repo in $repos) {
    $headRef = ""
    $lastCommit = ""

    try {
        Push-Location $repo.FullName
        $headRef = git rev-parse --abbrev-ref HEAD 2>$null
        $lastCommit = git log -1 --format="%h %s" 2>$null
        Pop-Location
    } catch {
        Pop-Location
    }

    Write-Host "  $($repo.Name)" -ForegroundColor White
    Write-Host "     Branch: $headRef" -ForegroundColor Gray
    Write-Host "     Latest: $lastCommit" -ForegroundColor Gray
    Write-Host ""
}

Write-Host "  --- workspace.yaml snippet ---" -ForegroundColor Cyan
Write-Host ""
foreach ($repo in $repos) {
    Write-Host "      - name: $($repo.Name)"
    Write-Host "        path: $($repo.Name)"
    Write-Host "        tech: []"
    Write-Host "        type: # api | ui | lib | service | infra"
}
Write-Host ""
