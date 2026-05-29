# Azura Fashion - Environment Fix Script
# This script moves the project to a stable location to avoid OneDrive file locks.

$projectName = "Azura_fashion"
$sourcePath = Get-Location
$targetPath = "C:\src\$projectName"

Write-Host "--- Azura Fashion: Senior Developer Env Fix ---" -ForegroundColor Cyan

if ($sourcePath -like "*OneDrive*") {
    Write-Host "[!] Detected OneDrive path. This is likely causing your file lock errors." -ForegroundColor Yellow
    
    if (!(Test-Path "C:\src")) {
        New-Item -ItemType Directory -Path "C:\src" -Force | Out-Null
    }

    Write-Host "[+] Migrating to stable path: $targetPath" -ForegroundColor Green
    
    # Robocopy is more reliable for large migrations
    robocopy . $targetPath /E /XD build .dart_tool .git .idea .vscode /XF *.log /MT:32
    
    Write-Host "`n[SUCCESS] Project migrated." -ForegroundColor Green
    Write-Host "[ACTION REQUIRED] Please close this VS Code window and open the folder: $targetPath" -ForegroundColor White
} else {
    Write-Host "[✓] Project is already in a stable location." -ForegroundColor Green
}

Write-Host "`n[+] Running final cleanup..." -ForegroundColor Cyan
flutter clean
flutter pub get

Write-Host "`nDone! Your environment is now optimized." -ForegroundColor Green
