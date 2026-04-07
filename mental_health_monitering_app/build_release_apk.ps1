# ========================================
# MindMate Release APK Build Script
# ========================================
# Clean build script for creating release APK

Write-Host "=== MindMate Release APK Builder ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Clean previous builds
Write-Host "[Step 1/4] Cleaning previous builds..." -ForegroundColor Yellow
flutter clean
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Cleaned successfully!" -ForegroundColor Green
} else {
    Write-Host "× Clean failed!" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 2: Get dependencies
Write-Host "[Step 2/4] Getting Flutter dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Dependencies ready!" -ForegroundColor Green
} else {
    Write-Host "× Failed to get dependencies!" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 3: Check for build issues
Write-Host "[Step 3/4] Checking for build issues..." -ForegroundColor Yellow
Write-Host "Running quick analysis..." -ForegroundColor White
# Just check basic compilation without full analysis
flutter build apk --debug --no-pub
if ($LASTEXITCODE -ne 0) {
    Write-Host "× Debug build failed. Check for compilation errors." -ForegroundColor Red
    exit 1
} else {
    Write-Host "✓ Debug build successful!" -ForegroundColor Green
}
Write-Host ""

# Step 4: Build Release APK
Write-Host "[Step 4/4] Building Release APK (this may take several minutes)..." -ForegroundColor Yellow
Write-Host "Building release version..." -ForegroundColor White
flutter build apk --release --no-pub
Write-Host ""

if ($LASTEXITCODE -eq 0) {
    Write-Host "==================================" -ForegroundColor Green
    Write-Host " ✓ APK BUILT SUCCESSFULLY! " -ForegroundColor Green
    Write-Host "==================================" -ForegroundColor Green
    Write-Host ""
    
    # Find the APK file
    $apkPath = "build\app\outputs\flutter-apk\app-release.apk"
    if (Test-Path $apkPath) {
        Write-Host "APK Location:" -ForegroundColor Cyan
        Write-Host "  $apkPath" -ForegroundColor White
        Write-Host ""
        
        $size = (Get-Item $apkPath).Length / 1MB
        Write-Host "File size: $($size.ToString('0.00')) MB" -ForegroundColor White
        Write-Host ""
        
        Write-Host "Next steps:" -ForegroundColor Yellow
        Write-Host "  1. Transfer the APK to your Android device" -ForegroundColor White
        Write-Host "  2. Enable 'Install from Unknown Sources' on your device" -ForegroundColor White
        Write-Host "  3. Install and enjoy MindMate!" -ForegroundColor White
        Write-Host ""
    } else {
        Write-Host "× APK file not found at expected location!" -ForegroundColor Red
    }
} else {
    Write-Host "× Release build failed!" -ForegroundColor Red
    Write-Host "Check the error messages above for details." -ForegroundColor Yellow
    exit 1
}

Write-Host "=== Build Process Complete ===" -ForegroundColor Cyan