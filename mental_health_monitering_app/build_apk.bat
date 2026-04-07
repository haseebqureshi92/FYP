@echo off
echo === Building APK ===

REM Set environment variables to reduce memory usage
set JAVA_OPTS=-Xmx512M
set GRADLE_OPTS=-Xmx512M

echo Cleaning previous builds...
flutter clean

echo Getting dependencies...
flutter pub get

echo Building APK (this may take a few minutes)...
flutter build apk --release --no-tree-shake-icons --no-pub

if %ERRORLEVEL% EQU 0 (
    echo APK built successfully!
    if exist "build\app\outputs\flutter-apk\app-release.apk" (
        for %%A in ("build\app\outputs\flutter-apk\app-release.apk") do (
            set size=%%~zA
        )
        echo APK Location: build\app\outputs\flutter-apk\app-release.apk
        echo File size: %size% bytes
    )
) else (
    echo Build failed. Check the errors above.
)
pause