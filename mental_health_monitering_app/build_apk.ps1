# PowerShell script to build Flutter APK with progress feedback
Write-Host "Starting Flutter APK build process..." -ForegroundColor Green

# Check if Java 17 is available
$javaVersion = java -version 2>&1 | Select-String "version" | ForEach-Object { $_.ToString() }
Write-Host "Java version: $javaVersion" -ForegroundColor Yellow

# Clean previous builds
Write-Host "Cleaning previous builds..." -ForegroundColor Yellow
flutter clean

# Get dependencies
Write-Host "Getting dependencies..." -ForegroundColor Yellow
flutter pub get

# Build APK
Write-Host "Building release APK..." -ForegroundColor Yellow
Write-Host "This may take several minutes..." -ForegroundColor Cyan

$startTime = Get-Date
flutter build apk --release
$endTime = Get-Date

$duration = $endTime - $startTime
Write-Host "Build completed in $($duration.Minutes) minutes and $($duration.Seconds) seconds" -ForegroundColor Green

# Check if APK was created
$apkPath = "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apkPath) {
    $apkSize = (Get-Item $apkPath).Length / 1MB
    Write-Host "APK created successfully!" -ForegroundColor Green
    Write-Host "APK Location: $(Resolve-Path $apkPath)" -ForegroundColor Cyan
    Write-Host "APK Size: $($apkSize.ToString("F2")) MB" -ForegroundColor Cyan
} else {
    Write-Host "APK build failed or APK not found!" -ForegroundColor Red
    Write-Host "Please check the error messages above." -ForegroundColor Red
}