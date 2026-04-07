Write-Host "==========================================" -ForegroundColor Green
Write-Host "Mental Health Monitoring App - API Setup" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green

Write-Host ""
Write-Host "To use the MindMate Assistant with Gemini AI, you need to set up your Gemini API key." -ForegroundColor Yellow
Write-Host ""
Write-Host "Steps to get your Gemini API key:" -ForegroundColor Cyan
Write-Host "1. Go to https://makersuite.google.com/app/apikey" -ForegroundColor White
Write-Host "2. Sign in with your Google account" -ForegroundColor White
Write-Host "3. Create or get an existing API key" -ForegroundColor White
Write-Host "4. Copy your API key" -ForegroundColor White
Write-Host ""

$apiKey = Read-Host "Please enter your Gemini API key"

if ($apiKey -eq "" -or $apiKey -eq "YOUR_GEMINI_API_KEY_HERE") {
    Write-Host "Invalid API key entered. Please get your API key from https://makersuite.google.com/app/apikey" -ForegroundColor Red
    exit 1
}

# Set the environment variable for the current session
$env:GEMINI_API_KEY = $apiKey

Write-Host ""
Write-Host "Environment variable GEMINI_API_KEY has been set for this session!" -ForegroundColor Green
Write-Host ""
Write-Host "To run the app with the API key, use the following command:" -ForegroundColor Yellow
Write-Host "flutter run" -ForegroundColor White
Write-Host ""

Write-Host "Note: If you close this PowerShell window, you'll need to set the environment variable again." -ForegroundColor Gray
Write-Host "For permanent setup, add the environment variable to your system settings." -ForegroundColor Gray
Write-Host ""
Write-Host "Alternatively, you can manually update the API key in lib/config/api_keys.dart" -ForegroundColor Gray