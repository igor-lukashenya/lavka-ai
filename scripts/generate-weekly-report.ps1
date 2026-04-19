<#
.SYNOPSIS
    Generates a weekly report by scanning git logs across all customer repos.

.DESCRIPTION
    Reads workspace.yaml to find all repos, scans git logs for the given week,
    and produces a markdown weekly report.

.PARAMETER ConfigPath
    Path to the customer workspace.yaml

.PARAMETER WeekOffset
    Weeks back from current week. 0 = this week, 1 = last week. Default: 0

.PARAMETER Author
    Optional git author name or email to filter commits

.PARAMETER OutputPath
    Optional output path. If not provided, outputs to console.

.EXAMPLE
    .\generate-weekly-report.ps1 -ConfigPath "..\configs\cargill\workspace.yaml" -WeekOffset 0
    .\generate-weekly-report.ps1 -ConfigPath "..\configs\cargill\workspace.yaml" -WeekOffset 1 -Author "igor"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$ConfigPath,

    [int]$WeekOffset = 0,

    [string]$Author = "",

    [string]$OutputPath = ""
)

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

Write-Host "`n📅 Generating weekly report: $yearWeek ($startDate to $($sunday.ToString('yyyy-MM-dd')))`n" -ForegroundColor Cyan

# Simple YAML parsing for base_path and repo paths
$configContent = Get-Content $ConfigPath -Raw
$basePath = ""
if ($configContent -match 'base_path:\s*"([^"]+)"') {
    $basePath = $matches[1]
}

if (-not $basePath -or -not (Test-Path $basePath)) {
    Write-Error "base_path not found or invalid in config: $basePath"
    exit 1
}

# Find all repo directories (repos with .git folder)
$repoDirs = Get-ChildItem -Path $basePath -Directory | Where-Object {
    Test-Path (Join-Path $_.FullName ".git")
}

$report = @()
$report += "# Weekly Report: $yearWeek"
$report += "**Period**: $startDate → $($sunday.ToString('yyyy-MM-dd'))"
$report += ""
$report += "## Summary"
$report += "<!-- TODO: Write 3-5 sentence summary -->"
$report += ""
$report += "## By Repository"
$report += ""

foreach ($repo in $repoDirs) {
    Push-Location $repo.FullName

    $gitArgs = @("log", "--after=$startDate", "--before=$endDate", "--oneline", "--no-merges")
    if ($Author) { $gitArgs += "--author=$Author" }

    $commits = & git @gitArgs 2>$null
    $commitCount = if ($commits) { ($commits | Measure-Object).Count } else { 0 }

    if ($commitCount -gt 0) {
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

$report += "## Next Week"
$report += "- [ ] <!-- TODO -->"
$report += ""
$report += "## Blockers / Risks"
$report += "- <!-- TODO -->"

$output = $report -join "`n"

if ($OutputPath) {
    $output | Out-File -FilePath $OutputPath -Encoding utf8
    Write-Host "✅ Report saved to: $OutputPath" -ForegroundColor Green
} else {
    Write-Host $output
}
