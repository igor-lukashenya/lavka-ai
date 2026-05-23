<#
.SYNOPSIS
    Scans a project workspace and lists all git repositories found.

.DESCRIPTION
    Discovers all git repositories under a project base path.
    Supports both multi-repo (multiple .git dirs) and monorepo (single .git at base)
    layouts. Useful for validating workspace.yaml or discovering new repos.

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

$cr3wRoot = Split-Path -Parent $PSScriptRoot

if ($Project) {
    $resolverScript = Join-Path (Join-Path $cr3wRoot "scripts") "resolve-config.ps1"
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

# Check for monorepo layout: base_path itself is a git repo
$baseIsRepo = Test-Path (Join-Path $BasePath ".git")

# Find child directories that are git repos (multi-repo layout)
$childRepos = Get-ChildItem -Path $BasePath -Directory | Where-Object {
    Test-Path (Join-Path $_.FullName ".git")
}

if ($baseIsRepo -and $childRepos.Count -eq 0) {
    # Monorepo layout: the base_path IS the single repository
    Write-Host "  Layout: MONOREPO (base_path is the git root)" -ForegroundColor Yellow
    Write-Host ""

    $headRef = ""
    $lastCommit = ""
    try {
        Push-Location $BasePath
        $headRef = git rev-parse --abbrev-ref HEAD 2>$null
        $lastCommit = git log -1 --format="%h %s" 2>$null
        Pop-Location
    } catch {
        Pop-Location
    }

    $repoName = Split-Path -Leaf $BasePath
    Write-Host "  $repoName (monorepo root)" -ForegroundColor White
    Write-Host "     Branch: $headRef" -ForegroundColor Gray
    Write-Host "     Latest: $lastCommit" -ForegroundColor Gray
    Write-Host ""

    # Well-known container directories (Nx/Turborepo/custom conventions)
    $containerDirs = @("apps", "packages", "libs", "services", "modules")
    $foundContainers = @()
    $containerApps = @()

    foreach ($container in $containerDirs) {
        $containerPath = Join-Path $BasePath $container
        if (Test-Path $containerPath) {
            $foundContainers += $container
            $subDirs = Get-ChildItem -Path $containerPath -Directory | Where-Object {
                $_.Name -notmatch '^\.' -and $_.Name -ne 'node_modules'
            }
            foreach ($sub in $subDirs) {
                $containerApps += [pscustomobject]@{
                    Container = $container
                    Name = $sub.Name
                    FullName = $sub.FullName
                    RelativePath = "$container/$($sub.Name)"
                }
            }
        }
    }

    # Discover top-level directories as potential modules (excluding containers)
    $topLevelModules = Get-ChildItem -Path $BasePath -Directory | Where-Object {
        $_.Name -notmatch '^\.' -and
        $_.Name -ne 'node_modules' -and $_.Name -ne 'bin' -and
        $_.Name -ne 'obj' -and $_.Name -ne 'dist' -and
        $_.Name -notin $containerDirs
    }

    function Get-ModuleType {
        param([string]$DirPath)
        if (Get-ChildItem -Path $DirPath -Filter "*.csproj" -ErrorAction SilentlyContinue) { return "api/lib (.NET)" }
        if (Get-ChildItem -Path $DirPath -Filter "*.sln" -ErrorAction SilentlyContinue) { return "api/lib (.NET)" }
        if (Test-Path (Join-Path $DirPath "package.json")) { return "ui/lib (Node)" }
        if (Test-Path (Join-Path $DirPath "Cargo.toml")) { return "lib (Rust)" }
        if (Test-Path (Join-Path $DirPath "go.mod")) { return "api/lib (Go)" }
        if (Test-Path (Join-Path $DirPath "pyproject.toml")) { return "api/lib (Python)" }
        return "unknown"
    }

    if ($foundContainers.Count -gt 0) {
        Write-Host "  Detected container directories: $($foundContainers -join ', ')" -ForegroundColor Cyan
        Write-Host ""

        foreach ($container in $foundContainers) {
            $apps = $containerApps | Where-Object { $_.Container -eq $container }
            if ($apps.Count -gt 0) {
                Write-Host "  $container/ ($($apps.Count) entries):" -ForegroundColor Cyan
                foreach ($app in $apps) {
                    $modType = Get-ModuleType -DirPath $app.FullName
                    Write-Host "     $($app.Name) [$modType]" -ForegroundColor Gray
                }
                Write-Host ""
            }
        }
    }

    if ($topLevelModules.Count -gt 0) {
        Write-Host "  Top-level directories:" -ForegroundColor Cyan
        foreach ($mod in $topLevelModules) {
            $modType = Get-ModuleType -DirPath $mod.FullName
            Write-Host "     $($mod.Name) [$modType]" -ForegroundColor Gray
        }
        Write-Host ""
    }

    # Generate workspace.yaml snippet
    Write-Host "  --- workspace.yaml snippet (monorepo) ---" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  layout: monorepo"
    Write-Host ""
    Write-Host "  repos:"
    Write-Host "    - name: $repoName"
    Write-Host "      path: ."
    Write-Host "      tech: []"
    Write-Host "      type: monorepo"

    if ($foundContainers.Count -gt 0) {
        Write-Host "      apps_dir: $($foundContainers[0])    # primary container directory"
    }

    Write-Host "      modules:"

    # List container apps first
    foreach ($app in $containerApps) {
        Write-Host "        - name: $($app.Name)"
        Write-Host "          path: $($app.RelativePath)"
        Write-Host "          tech: []"
        Write-Host "          type: # api | ui | lib | service | infra"
    }

    # Then top-level modules
    foreach ($mod in $topLevelModules) {
        Write-Host "        - name: $($mod.Name)"
        Write-Host "          path: $($mod.Name)"
        Write-Host "          tech: []"
        Write-Host "          type: # api | ui | lib | service | infra"
    }
    Write-Host ""
}
elseif ($childRepos.Count -gt 0) {
    # Multi-repo layout: multiple git repos under base_path
    Write-Host "  Layout: MULTI-REPO ($($childRepos.Count) repositories)" -ForegroundColor Green
    Write-Host ""

    foreach ($repo in $childRepos) {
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

    Write-Host "  --- workspace.yaml snippet (multi-repo) ---" -ForegroundColor Cyan
    Write-Host ""
    foreach ($repo in $childRepos) {
        Write-Host "      - name: $($repo.Name)"
        Write-Host "        path: $($repo.Name)"
        Write-Host "        tech: []"
        Write-Host "        type: # api | ui | lib | service | infra"
    }
    Write-Host ""
}
else {
    Write-Host "  No git repositories found." -ForegroundColor Yellow
    if ($baseIsRepo) {
        Write-Host "  Note: base_path has a .git but also contains child repos - hybrid layout" -ForegroundColor Yellow
    }
    exit 0
}
