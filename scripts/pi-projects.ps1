# CR3W Pi Project Launcher
# Add to your PowerShell profile:
#   . "C:\My Projects\cr3w\scripts\pi-projects.ps1"

function Get-CR3WProjectMap {
    $cr3wRoot = Split-Path -Parent $PSScriptRoot
    $machineProjectsPath = Join-Path $cr3wRoot ".local/machine.projects.json"

    if (-not (Test-Path $machineProjectsPath)) {
        return @{}
    }

    $raw = Get-Content $machineProjectsPath -Raw | ConvertFrom-Json
    $map = @{}
    if ($raw.projects) {
        foreach ($property in $raw.projects.PSObject.Properties) {
            $map[$property.Name] = [string]$property.Value
        }
    }
    return $map
}

function Open-PiProject {
    param([Parameter(Mandatory = $true)][string]$ProjectKey)

    $projects = Get-CR3WProjectMap
    if (-not $projects.ContainsKey($ProjectKey)) {
        Write-Host "Project key not mapped: $ProjectKey" -ForegroundColor Red
        return
    }

    $target = $projects[$ProjectKey]
    if (-not (Test-Path $target)) {
        Write-Host "Project path does not exist: $target" -ForegroundColor Red
        return
    }

    Set-Location $target
    pi
}

function pi-project {
    param([Parameter(Mandatory = $true)][string]$ProjectKey)
    Open-PiProject -ProjectKey $ProjectKey
}

function pi-na { Open-PiProject -ProjectKey "nutrient-analysis" }
function pi-gal { Open-PiProject -ProjectKey "galleon" }
function pi-de { Open-PiProject -ProjectKey "dairy-enteligen" }
function pi-cds { Open-PiProject -ProjectKey "cds-shared" }
function pi-cr3w { Set-Location (Split-Path -Parent $PSScriptRoot); pi }

function pi-list {
    $projects = Get-CR3WProjectMap

    Write-Host ""
    Write-Host "  Pi Project Shortcuts:" -ForegroundColor Cyan
    Write-Host "  ---------------------" -ForegroundColor Cyan
    Write-Host "  pi-project <key>  -> generic launcher" -ForegroundColor White
    Write-Host "  pi-na             -> nutrient-analysis" -ForegroundColor White
    Write-Host "  pi-gal            -> galleon" -ForegroundColor White
    Write-Host "  pi-de             -> dairy-enteligen" -ForegroundColor White
    Write-Host "  pi-cds            -> cds-shared" -ForegroundColor White
    Write-Host "  pi-cr3w          -> cr3w source repo" -ForegroundColor White
    Write-Host ""

    if ($projects.Count -gt 0) {
        Write-Host "  Mapped projects:" -ForegroundColor Cyan
        foreach ($key in ($projects.Keys | Sort-Object)) {
            Write-Host "  - $key -> $($projects[$key])" -ForegroundColor White
        }
        Write-Host ""
    }
}
