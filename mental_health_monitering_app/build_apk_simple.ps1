# Simple APK Build Script
Write-Host "=== Building MindMate APK ===" -ForegroundColor Cyan
Write-Host ""

# Clean previous builds
Write-Host "[1/3] Cleaning previous builds..." -ForegroundColor Yellow
flutter clean

# Get dependencies
Write-Host "[2/3] Getting dependencies..." -ForegroundColor Yellow
flutter pub get

# Build APK
Write-Host "[3/3] Building APK..." -ForegroundColor Yellow
flutter build apk --release --no-tree-shake-icons

Write-Host ""
Write-Host "=== Build Process Complete ===" -ForegroundColor Cyan