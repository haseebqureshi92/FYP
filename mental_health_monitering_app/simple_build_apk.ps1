# Simple APK Build Script
Write-Host "=== Simple MindMate APK Builder ===" -ForegroundColor Cyan
Write-Host ""

# Clean project
Write-Host "Cleaning project..." -ForegroundColor Yellow
flutter clean

# Get dependencies
Write-Host "Getting dependencies..." -ForegroundColor Yellow
flutter pub get

# Build APK with minimal configuration
Write-Host "Building APK..." -ForegroundColor Yellow
flutter build apk --release --no-tree-shake-icons --target-platform android-arm64

Write-Host "Build process completed!" -ForegroundColor Green