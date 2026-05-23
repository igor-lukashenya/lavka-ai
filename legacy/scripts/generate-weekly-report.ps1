<#
.SYNOPSIS
    Generates a weekly report by scanning git logs across project repos.

.DESCRIPTION
    Uses the CR3W settings resolver to find repo paths, scans git logs
    for the given week, and produces a markdown weekly report.
    Supports both multi-repo and monorepo project layouts.

.PARAMETER Project
    Project name (folder under configs/). Uses settings resolver for paths.

.PARAMETER Customer
    Optional customer filter. Finds all projects with matching customer and aggregates.

.PARAMETER WeekOffset
    Weeks back from current week. 0 = this week, 1 = last week. Default: 0

.PARAMETER Author
    Git author name or email to filter commits. If omitted, uses git.author from settings.

.PARAMETER OutputPath
    Output file path. If not provided, outputs to console.

.EXAMPLE
    .\generate-weekly-report.ps1 -Project nutrient-analysis
    .\generate-weekly-report.ps1 -Project nutrient-analysis -WeekOffset 1
    .\generate-weekly-report.ps1 -Customer Cargill
#>

param(
    [string]$Project = "",
    [string]$Customer = "",
    [int]$WeekOffset = 0,
    [string]$Author = "",
    [string]$OutputPath = ""
)

$cr3wRoot = Split-Path -Parent $PSScriptRoot
$resolverScript = Join-Path (Join-Path $cr3wRoot "scripts") "resolve-config.ps1"

# Resolve base path(s)
$projectPaths = @()

if ($Project) {
    $basePath = & powershell -ExecutionPolicy Bypass -File $resolverScript -Project $Project -Property "paths.projects.$Project"
    $basePath = ($basePath | Out-String).Trim()
    if ($basePath) { $projectPaths += @{ name = $Project; path = $basePath } }

} elseif ($Customer) {
    # Find all projects with matching customer
    $configsDir = Join-Path $cr3wRoot "configs"
    $projectDirs = Get-ChildItem -Path $configsDir -Directory | Where-Object { $_.Name -ne "_template" }
    foreach ($dir in $projectDirs) {
        $wsFile = Join-Path $dir.FullName "workspace.yaml"
        if (Test-Path $wsFile) {
            $wsContent = Get-Content $wsFile -Raw
            if ($wsContent -match "customer:\s*`"$Customer`"") {
                $pPath = & powershell -ExecutionPolicy Bypass -File $resolverScript -Project $dir.Name -Property "paths.projects.$($dir.Name)" 2>$null
                $pPath = ($pPath | Out-String).Trim()
                if ($pPath) { $projectPaths += @{ name = $dir.Name; path = $pPath } }
            }
        }
    }
} else {
    Write-Error "Specify either -Project or -Customer"
    Write-Host "  Example: .\generate-weekly-report.ps1 -Project nutrient-analysis" -ForegroundColor Yellow
    Write-Host "  Example: .\generate-weekly-report.ps1 -Customer Cargill" -ForegroundColor Yellow
    exit 1
}

if ($projectPaths.Count -eq 0) {
    Write-Error "No valid project paths found."
    exit 1
}

# Get author from settings if not provided
if (-not $Author) {
    $gitAuthor = & powershell -ExecutionPolicy Bypass -File $resolverScript -Property "git.author" 2>$null
    $gitAuthor = ($gitAuthor | Out-String).Trim()
    if ($gitAuthor) { $Author = $gitAuthor }
}

# Calculate week boundaries
$today = Get-Date
$daysToMonday = [int]$today.DayOfWeek - 1
if ($daysToMonday -lt 0) { $daysToMonday = 6 }
$monday = $today.AddDays(-$daysToMonday - (7 * $WeekOffset))
$sunday = $monday.AddDays(6)
$startDate = $monday.ToString("yyyy-MM-dd")
$endDate = $sunday.AddDays(1).ToString("yyyy-MM-dd")
$weekNumber = "W{0:D2}" -f [System.Globalization.CultureInfo]::CurrentCulture.Calendar.GetWeekOfYear($monday, [System.Globalization.CalendarWeekRule]::FirstFourDayWeek, [System.DayOfWeek]::Monday)
$yearWeek = "$($monday.Year)-$weekNumber"

$reportLabel = if ($Project) { $Project } elseif ($Customer) { $Customer } else { "unknown" }

Write-Host "" -ForegroundColor Cyan
Write-Host "  Generating weekly report: $reportLabel $yearWeek" -ForegroundColor Cyan
Write-Host "  Period: $startDate to $($sunday.ToString('yyyy-MM-dd'))" -ForegroundColor Cyan
if ($Author) { Write-Host "  Author: $Author" -ForegroundColor Cyan }
Write-Host ""

$report = @()
$report += "---"
$report += "type: weekly-report"
$report += "project: `"$reportLabel`""
if ($Customer) { $report += "customer: `"$Customer`"" }
$report += "week: `"$yearWeek`""
$report += "period: `"$startDate - $($sunday.ToString('yyyy-MM-dd'))`""
$report += "generated_by: cr3w"
$report += "generated_at: `"$(Get-Date -Format 'yyyy-MM-dd HH:mm')`""
$report += "status: draft"
$report += "tags:"
$report += "  - ai-generated"
$report += "  - weekly-report"
$report += "  - $reportLabel"
$report += "---"
$report += ""
$report += "# Weekly Report: $reportLabel - $yearWeek"
$report += "**Period**: $startDate to $($sunday.ToString('yyyy-MM-dd'))"
$report += ""
$report += "## Summary"
$report += "<!-- TODO: Write 3-5 sentence summary -->"
$report += ""

$totalCommits = 0
$touchedRepos = 0

function Get-GitReposForProject {
    param([string]$ProjectBasePath)

    $repos = @()

    # Check if base_path itself is a git repo (monorepo layout)
    $baseIsRepo = Test-Path (Join-Path $ProjectBasePath ".git")

    # Find child directories that are git repos (multi-repo layout)
    $childRepos = Get-ChildItem -Path $ProjectBasePath -Directory | Where-Object {
        Test-Path (Join-Path $_.FullName ".git")
    }

    if ($baseIsRepo -and $childRepos.Count -eq 0) {
        # Monorepo: the base_path IS the single repository
        $repos += [pscustomobject]@{ Name = (Split-Path -Leaf $ProjectBasePath); FullName = $ProjectBasePath }
    }
    elseif ($childRepos.Count -gt 0) {
        # Multi-repo: multiple git repos under base_path
        $repos += $childRepos
    }

    return $repos
}

foreach ($proj in $projectPaths) {
    $bp = $proj.path

    if (-not (Test-Path $bp)) { continue }

    $repoDirs = Get-GitReposForProject -ProjectBasePath $bp

    $projHasCommits = $false

    foreach ($repo in $repoDirs) {
        Push-Location $repo.FullName

        $gitArgs = @("log", "--after=$startDate", "--before=$endDate", "--oneline", "--no-merges")
        if ($Author) { $gitArgs += "--author=$Author" }

        $commits = & git @gitArgs 2>$null
        $commitCount = if ($commits) { ($commits | Measure-Object).Count } else { 0 }

        if ($commitCount -gt 0) {
            if (-not $projHasCommits) {
                $report += "## $($proj.name)"
                $report += ""
                $projHasCommits = $true
            }

            $touchedRepos++
            $totalCommits += $commitCount

            $report += "### $($repo.Name) ($commitCount commits)"
            $report += "| Hash | Message |"
            $report += "|------|---------|"
            foreach ($c in $commits) {
                $hash = $c.Substring(0, [Math]::Min(7, $c.Length))
                $msg = if ($c.Length -gt 8) { $c.Substring(8) } else { "" }
                $report += "| $hash | $msg |"
            }
            $report += ""
        }

        Pop-Location
    }
}

if ($totalCommits -eq 0) {
    $report += "*No commits found for this period.*"
    $report += ""
}

$report += "## Next Week"
$report += "- <!-- TODO -->"
$report += ""
$report += "## Blockers / Risks"
$report += "- <!-- TODO -->"

$output = $report -join "`n"

if ($OutputPath) {
    $output | Out-File -FilePath $OutputPath -Encoding utf8
    Write-Host "  Report saved to: $OutputPath" -ForegroundColor Green
} else {
    Write-Host $output
}

Write-Host ""
Write-Host "  $touchedRepos repos, $totalCommits commits" -ForegroundColor Gray
Write-Host ""
