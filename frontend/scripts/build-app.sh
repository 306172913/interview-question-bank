#!/bin/bash
# =============================================
# Build Script: 面试题库学习系统 → App
# Prerequisites: Node.js 18+, Capacitor CLI
# =============================================

PLATFORM=${1:-android}

echo -e "\033[36m=== Building Interview Question Bank App ===\033[0m"

# Step 1: Install dependencies
echo -e "\033[33m[1/4] Installing npm dependencies...\033[0m"
npm install

# Step 2: Build Vue 3 frontend
echo -e "\033[33m[2/4] Building Vue 3 frontend...\033[0m"
npm run build

if [ $? -ne 0 ]; then
    echo -e "\033[31mBuild failed! Check errors above.\033[0m"
    exit 1
fi

# Step 3: Sync to Capacitor
echo -e "\033[33m[3/4] Syncing to Capacitor...\033[0m"
npx cap sync

# Step 4: Build native app
if [ "$PLATFORM" = "android" ]; then
    echo -e "\033[33m[4/4] Opening Android Studio...\033[0m"
    echo ""
    echo -e "\033[36mTo build APK:\033[0m"
    echo "  1. Open Android Studio and open the 'android/' directory"
    echo "  2. Build > Build Bundle(s) / APK(s) > Build APK(s)"
    echo "  3. APK will be at: android/app/build/outputs/apk/debug/app-debug.apk"
    echo ""
    echo -e "\033[36mOr use command line:\033[0m"
    echo "  cd android && ./gradlew assembleDebug"
    echo ""

    npx cap open android
elif [ "$PLATFORM" = "ios" ]; then
    echo -e "\033[33m[4/4] Opening Xcode...\033[0m"
    echo ""
    echo -e "\033[36mTo build IPA:\033[0m"
    echo "  1. In Xcode, select Product > Archive"
    echo "  2. Export via Organizer window"
    echo ""

    npx cap open ios
fi

echo -e "\033[32m=== Build Complete ===\033[0m"
