@echo off
echo === Building APK ===

echo Cleaning previous builds...
flutter clean

echo Getting dependencies...
flutter pub get

echo Building APK (this may take a few minutes)...
flutter build apk --release --no-tree-shake-icons

if %ERRORLEVEL% EQU 0 (
    echo APK built successfully!
    if exist "build\app\outputs\flutter-apk\app-release.apk" (
        echo APK Location: build\app\outputs\flutter-apk\app-release.apk
    )
) else (
    echo Build failed. Check the errors above.
)

pause