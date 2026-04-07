# ========================================
# MindMate APK Build Script
# ========================================
# This script will help you build the APK for your Mental Health App

Write-Host "=== MindMate APK Builder ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check Java version
Write-Host "[Step 1/4] Checking Java version..." -ForegroundColor Yellow
$javaVersion = java -version 2>&1 | Select-String "version" | ForEach-Object { $_.ToString() }
Write-Host "Current Java: $javaVersion" -ForegroundColor White

if ($javaVersion -like "*25*") {
    Write-Host ""
    Write-Host "ERROR: Java 25 detected. Flutter requires Java 17 or 21." -ForegroundColor Red
    Write-Host ""
    Write-Host "SOLUTION: Please install Java 17:" -ForegroundColor Yellow
    Write-Host "   1. Download from: https://adoptium.net/temurin/releases/?version=17" -ForegroundColor White
    Write-Host "   2. Or run: winget install EclipseAdoptium.Temurin.17.JDK" -ForegroundColor White
    Write-Host ""
    Write-Host "After installation, run this script again or manually set:" -ForegroundColor Yellow
    Write-Host '   $env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot"' -ForegroundColor White
    Write-Host ""
    
    # Ask if user wants to auto-install
    $response = Read-Host "Would you like to install Java 17 now using winget? (y/n)"
    if ($response -eq 'y' -or $response -eq 'Y') {
        Write-Host "Installing Java 17..." -ForegroundColor Green
        winget install EclipseAdoptium.Temurin.17.JDK --silent
        
        Write-Host "Java 17 installed! Please restart this script." -ForegroundColor Green
        exit
    } else {
        Write-Host "Please install Java 17 manually and run this script again." -ForegroundColor Yellow
        exit
    }
}

Write-Host "✓ Java version is compatible!" -ForegroundColor Green
Write-Host ""

# Step 2: Clean previous builds
Write-Host "[Step 2/4] Cleaning previous builds..." -ForegroundColor Yellow
flutter clean
Write-Host "✓ Cleaned successfully!" -ForegroundColor Green
Write-Host ""

# Step 3: Get dependencies
Write-Host "[Step 3/4] Getting Flutter dependencies..." -ForegroundColor Yellow
flutter pub get
Write-Host "✓ Dependencies ready!" -ForegroundColor Green
Write-Host ""

# Step 4: Build APK
Write-Host "[Step 4/4] Building APK (this may take a few minutes)..." -ForegroundColor Yellow
flutter build apk --release

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "==================================" -ForegroundColor Green
    Write-Host " ✓ APK BUILT SUCCESSFULLY! " -ForegroundColor Green
    Write-Host "==================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "APK Location:" -ForegroundColor Cyan
    Write-Host "  build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor White
    Write-Host ""
    Write-Host "File size:" -ForegroundColor Cyan
    $apkPath = "build\app\outputs\flutter-apk\app-release.apk"
    if (Test-Path $apkPath) {
        $size = (Get-Item $apkPath).Length / 1MB
        Write-Host "  $($size.ToString('0.00')) MB" -ForegroundColor White
    }
    else {
        Write-Host "  APK file not found" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "  1. Transfer the APK to your Android device" -ForegroundColor White
    Write-Host "  2. Enable 'Install from Unknown Sources' on your device" -ForegroundColor White
    Write-Host "  3. Install and enjoy MindMate!" -ForegroundColor White
    Write-Host ""
}
else {
    Write-Host ""
    Write-Host "× Build failed. Check the errors above." -ForegroundColor Red
    Write-Host ""
}

Write-Host "=== Build Process Complete ===" -ForegroundColor Cyan