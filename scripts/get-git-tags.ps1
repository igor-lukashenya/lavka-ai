<#
.SYNOPSIS
    Detects git tags and version patterns in a repository.

.DESCRIPTION
    Lists recent tags, identifies version patterns, and provides tag-to-tag
    ranges for release notes generation.

.PARAMETER RepoPath
    Path to the git repository.

.PARAMETER Count
    Number of recent tags to return. Default: 10

.PARAMETER Format
    Output format: "text" (default) or "json"

.EXAMPLE
    .\get-git-tags.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API"
    .\get-git-tags.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API" -Format json
    .\get-git-tags.ps1 -RepoPath "C:\Cargill\Nutrient-Analysis-API" -Count 5
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath,

    [int]$Count = 10,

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

# Get tags sorted by version (descending)
$tagsRaw = & git tag --sort=-v:refname 2>$null
if (-not $tagsRaw) {
    # Fallback: sort by creation date
    $tagsRaw = & git tag --sort=-creatordate 2>$null
}

Pop-Location

$repoName = Split-Path $RepoPath -Leaf

if (-not $tagsRaw) {
    $result = @{
        repo = $repoName
        tags = @()
        latest = $null
        previous = $null
        has_tags = $false
    }

    switch ($Format) {
        "json" { $result | ConvertTo-Json -Depth 3 }
        "text" { Write-Host "  $repoName - no tags found" -ForegroundColor Yellow }
    }
    exit 0
}

# Parse tags
$allTags = @()
foreach ($t in $tagsRaw) {
    $tag = $t.Trim()
    if (-not $tag) { continue }

    # Get tag date
    Push-Location $RepoPath
    $tagDate = & git log -1 --format="%ai" $tag 2>$null
    $tagDate = if ($tagDate) { ($tagDate | Out-String).Trim().Substring(0, 10) } else { "" }
    Pop-Location

    $allTags += @{
        name = $tag
        date = $tagDate
    }

    if ($allTags.Count -ge $Count) { break }
}

$latest = if ($allTags.Count -gt 0) { $allTags[0] } else { $null }
$previous = if ($allTags.Count -gt 1) { $allTags[1] } else { $null }

$result = @{
    repo     = $repoName
    tags     = $allTags
    latest   = $latest
    previous = $previous
    has_tags = ($allTags.Count -gt 0)
    range    = if ($latest -and $previous) { "$($previous.name)..$($latest.name)" } else { "" }
}

switch ($Format) {
    "json" {
        $result | ConvertTo-Json -Depth 4
    }
    "text" {
        Write-Host "  $repoName" -ForegroundColor White
        if ($latest) {
            Write-Host "    Latest:   $($latest.name) ($($latest.date))" -ForegroundColor Green
        }
        if ($previous) {
            Write-Host "    Previous: $($previous.name) ($($previous.date))" -ForegroundColor Gray
        }
        if ($result.range) {
            Write-Host "    Range:    $($result.range)" -ForegroundColor Cyan
        }
        if ($allTags.Count -gt 2) {
            Write-Host "    All tags:" -ForegroundColor Gray
            foreach ($t in $allTags) {
                Write-Host "      $($t.name) ($($t.date))" -ForegroundColor Gray
            }
        }
    }
}
