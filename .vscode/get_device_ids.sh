#!/bin/bash
# Helper script to get current device IDs for VS Code launch.json

echo "🔍 Scanning for available Flutter devices..."
echo ""

echo "📱 iOS Devices:"
flutter devices | grep "iPhone" | grep -v "wirelessly"
echo ""

echo "🤖 Android Devices:"
flutter devices | grep "emulator"
echo ""

echo "🌐 Other Devices:"
flutter devices | grep -E "(macOS|Chrome)"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Instructions:"
echo ""
echo "1. Copy the device ID (middle column)"
echo "2. Update .vscode/launch.json"
echo "3. Replace 'deviceId' value with copied ID"
echo ""
echo "Example:"
echo "  \"deviceId\": \"emulator-5554\"  ← Use this format"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
