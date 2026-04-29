<#
.SYNOPSIS
    Validates the Archon setup on the current machine.

.DESCRIPTION
    Checks that all configuration, paths, agents, and skills are properly set up.

.EXAMPLE
    .\validate-setup.ps1
    .\validate-setup.ps1 -Verbose
#>

param(
    [switch]$Verbose
)

$archonRoot = Split-Path -Parent $PSScriptRoot
$errors = 0
$warnings = 0
$passed = 0

function Write-Check {
    param([string]$Label, [bool]$Ok, [string]$Detail = "")
    if ($Ok) {
        Write-Host "  [PASS] $Label" -ForegroundColor Green
        if ($Verbose -and $Detail) { Write-Host "         $Detail" -ForegroundColor Gray }
        $script:passed++
    } else {
        Write-Host "  [FAIL] $Label" -ForegroundColor Red
        if ($Detail) { Write-Host "         $Detail" -ForegroundColor Yellow }
        $script:errors++
    }
}

function Write-Warn {
    param([string]$Label, [string]$Detail = "")
    Write-Host "  [WARN] $Label" -ForegroundColor Yellow
    if ($Detail) { Write-Host "         $Detail" -ForegroundColor Gray }
    $script:warnings++
}

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host "  $('-' * $Title.Length)" -ForegroundColor Cyan
}

# =========================================================================
Write-Host ""
Write-Host "  Archon Setup Validation" -ForegroundColor White
Write-Host "  =======================" -ForegroundColor White
Write-Host "  Root: $archonRoot" -ForegroundColor Gray

# =========================================================================
Write-Section "Settings Files"

$settingsYaml = Join-Path $archonRoot "settings.yaml"
$settingsLocal = Join-Path $archonRoot "settings.local.yaml"
$settingsTemplate = Join-Path $archonRoot "settings.local.yaml.template"

Write-Check "settings.yaml exists" (Test-Path $settingsYaml)
Write-Check "settings.local.yaml.template exists" (Test-Path $settingsTemplate)
Write-Check "settings.local.yaml exists" (Test-Path $settingsLocal) "Copy settings.local.yaml.template and fill in your paths"

# Parse local settings for path values
$vaultPath = ""
$projects = @{}

if (Test-Path $settingsLocal) {
    $localContent = Get-Content $settingsLocal -Raw
    if ($localContent -match 'obsidian_vault:\s*"([^"]+)"') {
        $vaultPath = $matches[1]
    }
    $inProjects = $false
    foreach ($line in (Get-Content $settingsLocal)) {
        if ($line -match '^\s+projects:\s*$') { $inProjects = $true; continue }
        if ($inProjects -and $line -match '^\s+(\S+):\s*"([^"]*)"') {
            $projects[$matches[1]] = $matches[2]
        }
        if ($inProjects -and $line -match '^\S') { $inProjects = $false }
    }
}

# =========================================================================
Write-Section "Paths"

if ($vaultPath) {
    Write-Check "Obsidian vault path set" $true $vaultPath
    Write-Check "Obsidian vault exists on disk" (Test-Path $vaultPath) $vaultPath
} else {
    Write-Check "Obsidian vault path set" $false "Set paths.obsidian_vault in settings.local.yaml"
}

# =========================================================================
Write-Section "Project Configs"

$configsDir = Join-Path $archonRoot "configs"
$projectDirs = Get-ChildItem -Path $configsDir -Directory | Where-Object {
    $_.Name -ne "_template" -and $_.Name -ne "cargill" -and $_.Name -ne "angry-armada"
}

foreach ($dir in $projectDirs) {
    $pName = $dir.Name
    $wsYaml = Join-Path $dir.FullName "workspace.yaml"
    $ctxMd = Join-Path $dir.FullName "context.md"

    Write-Check "configs/$pName/workspace.yaml exists" (Test-Path $wsYaml)
    Write-Check "configs/$pName/context.md exists" (Test-Path $ctxMd)

    if ($projects.ContainsKey($pName) -and $projects[$pName]) {
        $pPath = $projects[$pName]
        Write-Check "Project '$pName' path configured" $true $pPath
        Write-Check "Project '$pName' path exists on disk" (Test-Path $pPath) $pPath

        # Check repos exist
        if ((Test-Path $wsYaml) -and (Test-Path $pPath)) {
            $wsContent = Get-Content $wsYaml -Raw
            $repoNames = @()
            $pathMatches = [regex]::Matches($wsContent, 'path:\s+(\S+)')
            foreach ($m in $pathMatches) {
                $repoName = $m.Groups[1].Value
                if ($repoName -notmatch '\{') {
                    $repoNames += $repoName
                }
            }

            $existCount = 0
            $missingRepos = @()
            foreach ($r in $repoNames) {
                $repoPath = Join-Path $pPath $r
                if (Test-Path $repoPath) { $existCount++ }
                else { $missingRepos += $r }
            }

            $total = $repoNames.Count
            if ($total -gt 0) {
                Write-Check "Project '$pName' repos ($existCount/$total on disk)" ($existCount -eq $total)
                if ($missingRepos.Count -gt 0 -and $Verbose) {
                    foreach ($mr in $missingRepos) {
                        Write-Host "         Missing: $mr" -ForegroundColor Yellow
                    }
                }
            }
        }
    } else {
        Write-Warn "Project '$pName' has no path in settings.local.yaml"
    }
}

# =========================================================================
Write-Section "Pi Agents"

$agentsDir = Join-Path (Join-Path $archonRoot ".pi") "agents"
if (Test-Path $agentsDir) {
    $agentFiles = Get-ChildItem -Path $agentsDir -Filter "*.md" | Where-Object { $_.Name -notmatch '\.chain\.md$' }
    $chainFiles = Get-ChildItem -Path $agentsDir -Filter "*.chain.md"

    Write-Check "Pi agents directory exists" $true
    Write-Check "Agent files found ($($agentFiles.Count))" ($agentFiles.Count -gt 0)

    if ($Verbose) {
        foreach ($a in $agentFiles) {
            Write-Host "         Agent: $($a.BaseName)" -ForegroundColor Gray
        }
    }

    Write-Check "Chain files found ($($chainFiles.Count))" ($chainFiles.Count -gt 0)

    if ($Verbose) {
        foreach ($c in $chainFiles) {
            $cName = $c.Name -replace '\.chain\.md$', ''
            Write-Host "         Chain: $cName" -ForegroundColor Gray
        }
    }
} else {
    Write-Check "Pi agents directory exists" $false "Expected: .pi/agents/"
}

# =========================================================================
Write-Section "Pi Skills"

$skillsDir = Join-Path (Join-Path $archonRoot ".pi") "skills"
if (Test-Path $skillsDir) {
    $skillDirs = Get-ChildItem -Path $skillsDir -Directory
    Write-Check "Pi skills directory exists" $true
    Write-Check "Skills found ($($skillDirs.Count))" ($skillDirs.Count -gt 0)

    foreach ($s in $skillDirs) {
        $skillMd = Join-Path $s.FullName "SKILL.md"
        Write-Check "Skill '$($s.Name)' has SKILL.md" (Test-Path $skillMd)
    }
} else {
    Write-Check "Pi skills directory exists" $false "Expected: .pi/skills/"
}

# =========================================================================
Write-Section "Pi Settings"

$piSettings = Join-Path (Join-Path $archonRoot ".pi") "settings.json"
Write-Check ".pi/settings.json exists" (Test-Path $piSettings)

# =========================================================================
Write-Section "Templates"

$templatesDir = Join-Path $archonRoot "templates"
if (Test-Path $templatesDir) {
    $templateFiles = Get-ChildItem -Path $templatesDir -Filter "*.md"
    Write-Check "Templates directory exists" $true
    Write-Check "Template files found ($($templateFiles.Count))" ($templateFiles.Count -gt 0)
} else {
    Write-Check "Templates directory exists" $false "Expected: templates/"
}

# =========================================================================
Write-Section "Scripts"

$scriptsDir = Join-Path $archonRoot "scripts"
Write-Check "resolve-config.ps1 exists" (Test-Path (Join-Path $scriptsDir "resolve-config.ps1"))
Write-Check "generate-weekly-report.ps1 exists" (Test-Path (Join-Path $scriptsDir "generate-weekly-report.ps1"))
Write-Check "scan-repos.ps1 exists" (Test-Path (Join-Path $scriptsDir "scan-repos.ps1"))
Write-Check "parse-git-tickets.ps1 exists" (Test-Path (Join-Path $scriptsDir "parse-git-tickets.ps1"))
Write-Check "get-git-tags.ps1 exists" (Test-Path (Join-Path $scriptsDir "get-git-tags.ps1"))
Write-Check "get-git-diff-files.ps1 exists" (Test-Path (Join-Path $scriptsDir "get-git-diff-files.ps1"))

# =========================================================================
Write-Host ""
Write-Host "  Results" -ForegroundColor White
Write-Host "  -------" -ForegroundColor White
Write-Host "  Passed:   $passed" -ForegroundColor Green
if ($warnings -gt 0) { Write-Host "  Warnings: $warnings" -ForegroundColor Yellow }
if ($errors -gt 0) { Write-Host "  Failed:   $errors" -ForegroundColor Red }

if ($errors -eq 0 -and $warnings -eq 0) {
    Write-Host ""
    Write-Host "  All checks passed. Archon is ready to use." -ForegroundColor Green
} elseif ($errors -eq 0) {
    Write-Host ""
    Write-Host "  Setup is functional with $warnings warning(s)." -ForegroundColor Yellow
} else {
    Write-Host ""
    Write-Host "  Setup has $errors issue(s). See details above." -ForegroundColor Red
}

Write-Host ""
exit $errors
