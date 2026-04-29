<#
.SYNOPSIS
    Parses git logs and extracts ticket IDs from commit messages.

.DESCRIPTION
    Scans git repos for commits in a date range or tag range, extracts ticket IDs
    using configurable patterns, groups commits by ticket, and returns structured output.

.PARAMETER RepoPath
    Path to the git repository.

.PARAMETER StartDate
    Start date for git log (inclusive). Format: YYYY-MM-DD

.PARAMETER EndDate
    End date for git log (exclusive). Format: YYYY-MM-DD

.PARAMETER FromTag
    Start tag for tag-based range (exclusive). Overrides StartDate/EndDate.

.PARAMETER ToTag
    End tag for tag-based range (inclusive). Overrides StartDate/EndDate.

.PARAMETER TicketPattern
    Regex pattern for ticket IDs. E.g., "NA-\d+" for Jira, "#\d+" for GitHub.

.PARAMETER AuthorFilter
    Optional git author name or email to filter commits.

.PARAMETER Format
    Output format: "text" (default) or "json"

.EXAMPLE
    .\parse-git-tickets.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API" -StartDate "2026-04-21" -EndDate "2026-04-28" -TicketPattern "COR-\d+"
    .\parse-git-tickets.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API" -FromTag "1.172.4" -ToTag "1.172.5" -TicketPattern "COR-\d+"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath,

    [string]$StartDate = "",
    [string]$EndDate = "",

    [string]$FromTag = "",
    [string]$ToTag = "",

    [string]$TicketPattern = "",
    [string]$AuthorFilter = "",

    [ValidateSet("text", "json")]
    [string]$Format = "text"
)

if (-not (Test-Path $RepoPath)) {
    Write-Error "Repository path not found: $RepoPath"
    exit 1
}

$gitDir = Join-Path $RepoPath ".git"
if (-not (Test-Path $gitDir)) {
    Write-Error "Not a git repository: $RepoPath"
    exit 1
}

Push-Location $RepoPath

# Build git log args — tag-based or date-based
if ($FromTag -and $ToTag) {
    $rangeSpec = "$FromTag..$ToTag"
    $gitArgs = @("log", $rangeSpec, "--format=%H|%an|%ae|%s", "--no-merges")
    $mergeArgs = @("log", $rangeSpec, "--format=%H|%an|%ae|%s", "--merges")
} elseif ($StartDate -and $EndDate) {
    $gitArgs = @("log", "--after=$StartDate", "--before=$EndDate", "--format=%H|%an|%ae|%s", "--no-merges")
    $mergeArgs = @("log", "--after=$StartDate", "--before=$EndDate", "--format=%H|%an|%ae|%s", "--merges")
} else {
    Pop-Location
    Write-Error "Specify either -FromTag/-ToTag or -StartDate/-EndDate"
    exit 1
}

if ($AuthorFilter) {
    $gitArgs += "--author=$AuthorFilter"
    $mergeArgs += "--author=$AuthorFilter"
}

$rawLog = & git @gitArgs 2>$null
$rawMerges = & git @mergeArgs 2>$null

Pop-Location

$repoName = Split-Path $RepoPath -Leaf

# Parse commits
$commits = @()
$tickets = @{}
$authors = @{}

foreach ($line in $rawLog) {
    if (-not $line -or $line.Length -lt 10) { continue }

    $parts = $line -split '\|', 4
    if ($parts.Count -lt 4) { continue }

    $hash = $parts[0].Substring(0, 7)
    $authorName = $parts[1]
    $authorEmail = $parts[2]
    $message = $parts[3]

    $commits += @{
        hash    = $hash
        author  = $authorName
        email   = $authorEmail
        message = $message
        repo    = $repoName
    }

    # Track authors
    if (-not $authors.ContainsKey($authorName)) {
        $authors[$authorName] = @{ commits = 0; email = $authorEmail }
    }
    $authors[$authorName].commits++

    # Extract ticket IDs
    if ($TicketPattern) {
        $ticketMatches = [regex]::Matches($message, $TicketPattern)
        foreach ($m in $ticketMatches) {
            $ticketId = $m.Value
            if (-not $tickets.ContainsKey($ticketId)) {
                $tickets[$ticketId] = @{
                    id      = $ticketId
                    commits = @()
                    authors = @()
                }
            }
            $tickets[$ticketId].commits += "$hash $message"
            if ($tickets[$ticketId].authors -notcontains $authorName) {
                $tickets[$ticketId].authors += $authorName
            }
        }
    }
}

# Parse merge commits (PRs)
$merges = @()
foreach ($line in $rawMerges) {
    if (-not $line -or $line.Length -lt 10) { continue }

    $parts = $line -split '\|', 4
    if ($parts.Count -lt 4) { continue }

    $merges += @{
        hash    = $parts[0].Substring(0, 7)
        author  = $parts[1]
        message = $parts[3]
        repo    = $repoName
    }
}

# Output
$result = @{
    repo       = $repoName
    period     = "$StartDate to $EndDate"
    commits    = $commits
    merges     = $merges
    tickets    = $tickets.Values
    authors    = $authors
    stats      = @{
        total_commits = $commits.Count
        total_merges  = $merges.Count
        total_tickets = $tickets.Count
        total_authors = $authors.Count
    }
}

switch ($Format) {
    "json" {
        $result | ConvertTo-Json -Depth 5
    }
    "text" {
        $repoDisplay = $result.repo
        Write-Host "  $repoDisplay - $($result.stats.total_commits) commits, $($result.stats.total_merges) merges, $($result.stats.total_tickets) tickets" -ForegroundColor White

        if ($commits.Count -gt 0) {
            foreach ($c in $commits) {
                Write-Host "    $($c.hash) $($c.message)" -ForegroundColor Gray
            }
        }

        if ($tickets.Count -gt 0) {
            Write-Host "    Tickets: $($tickets.Keys -join ', ')" -ForegroundColor Yellow
        }

        if ($merges.Count -gt 0) {
            Write-Host "    Merges:" -ForegroundColor Cyan
            foreach ($m in $merges) {
                Write-Host "      $($m.hash) $($m.message)" -ForegroundColor Gray
            }
        }
    }
}
