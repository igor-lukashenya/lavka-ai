# Pi Project Launcher
# Add to your PowerShell profile: . "C:\My Projects\archon\scripts\pi-projects.ps1"

function pi-na { Set-Location "C:\Cargill\Nutrient Analysis"; pi }
function pi-gal { Set-Location "C:\Cargill\Galleon"; pi }
function pi-de { Set-Location "C:\Cargill\Dairy Enteligen"; pi }
function pi-cds { Set-Location "C:\Cargill\CDS"; pi }
function pi-archon { Set-Location "C:\My Projects\archon"; pi }

# List available project shortcuts
function pi-list {
    Write-Host ""
    Write-Host "  Pi Project Shortcuts:" -ForegroundColor Cyan
    Write-Host "  ─────────────────────"
    Write-Host "  pi-na      → Nutrient Analysis  (C:\Cargill\Nutrient Analysis)"
    Write-Host "  pi-gal     → Galleon            (C:\Cargill\Galleon)"
    Write-Host "  pi-de      → Dairy Enteligen    (C:\Cargill\Dairy Enteligen)"
    Write-Host "  pi-cds     → CDS Shared Libs    (C:\Cargill\CDS)"
    Write-Host "  pi-archon  → Archon (configs)   (C:\My Projects\archon)"
    Write-Host ""
}
