# =============================================
# Build Script: 面试题库学习系统 → App
# Prerequisites: Node.js 18+, Capacitor CLI
# =============================================

param (
    [string]$Platform = "android"
)

Write-Host "=== Building Interview Question Bank App ===" -ForegroundColor Cyan

# Step 1: Install dependencies
Write-Host "[1/4] Installing npm dependencies..." -ForegroundColor Yellow
npm install

# Step 2: Build Vue 3 frontend
Write-Host "[2/4] Building Vue 3 frontend..." -ForegroundColor Yellow
npm run build

if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed! Check errors above." -ForegroundColor Red
    exit 1
}

# Step 3: Sync to Capacitor
Write-Host "[3/4] Syncing to Capacitor..." -ForegroundColor Yellow
npx cap sync

# Step 4: Build native app
if ($Platform -eq "android") {
    Write-Host "[4/4] Opening Android Studio..." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "To build APK:" -ForegroundColor Cyan
    Write-Host "  1. Open Android Studio and open the 'android/' directory" -ForegroundColor White
    Write-Host "  2. Build > Build Bundle(s) / APK(s) > Build APK(s)" -ForegroundColor White
    Write-Host "  3. APK will be at: android/app/build/outputs/apk/debug/app-debug.apk" -ForegroundColor White
    Write-Host ""
    Write-Host "Or use command line:" -ForegroundColor Cyan
    Write-Host "  cd android && ./gradlew assembleDebug" -ForegroundColor White

    npx cap open android
} elseif ($Platform -eq "ios") {
    Write-Host "[4/4] Opening Xcode..." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "To build IPA:" -ForegroundColor Cyan
    Write-Host "  1. In Xcode, select Product > Archive" -ForegroundColor White
    Write-Host "  2. Export via Organizer window" -ForegroundColor White
    Write-Host ""

    npx cap open ios
}

Write-Host "=== Build Complete ===" -ForegroundColor Green
