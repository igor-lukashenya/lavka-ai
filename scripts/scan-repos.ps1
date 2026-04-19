<#
.SYNOPSIS
    Scans a customer workspace and lists all git repositories found.

.DESCRIPTION
    Discovers all git repositories under a customer base path.
    Useful for validating workspace.yaml or discovering new repos.

.PARAMETER BasePath
    The root directory of the customer workspace (e.g., C:\Cargill)

.EXAMPLE
    .\scan-repos.ps1 -BasePath "C:\Cargill"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$BasePath
)

if (-not (Test-Path $BasePath)) {
    Write-Error "Path not found: $BasePath"
    exit 1
}

Write-Host "`n🔍 Scanning for git repositories under: $BasePath`n" -ForegroundColor Cyan

$repos = Get-ChildItem -Path $BasePath -Directory | Where-Object {
    Test-Path (Join-Path $_.FullName ".git")
}

if ($repos.Count -eq 0) {
    Write-Host "No git repositories found." -ForegroundColor Yellow
    exit 0
}

Write-Host "Found $($repos.Count) repositories:`n" -ForegroundColor Green

foreach ($repo in $repos) {
    $gitDir = Join-Path $repo.FullName ".git"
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

    Write-Host "  📁 $($repo.Name)" -ForegroundColor White
    Write-Host "     Branch: $headRef" -ForegroundColor Gray
    Write-Host "     Latest: $lastCommit" -ForegroundColor Gray
    Write-Host ""
}

# Output as YAML-friendly list
Write-Host "`n--- workspace.yaml snippet ---`n" -ForegroundColor Cyan
foreach ($repo in $repos) {
    Write-Host "      - name: $($repo.Name)"
    Write-Host "        path: $($repo.Name)"
    Write-Host "        tech: []"
    Write-Host "        type: # api | ui | lib | service | infra"
}
