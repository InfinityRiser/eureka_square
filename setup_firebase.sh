#!/bin/bash

# Firebase Setup Script for Eureka Square
# Run this script to configure Firebase for your project

echo "🔥 Firebase Setup for Eureka Square"
echo "======================================"
echo ""

# Check if FlutterFire CLI is installed
if ! command -v flutterfire &> /dev/null; then
    echo "📦 Installing FlutterFire CLI..."
    dart pub global activate flutterfire_cli
else
    echo "✅ FlutterFire CLI already installed"
fi

echo ""
echo "🔑 Please make sure you have:"
echo "  1. Created a Firebase project at https://console.firebase.google.com"
echo "  2. Logged into Firebase CLI (firebase login)"
echo ""

read -p "Press Enter to continue..."

echo ""
echo "🚀 Configuring Firebase..."
echo ""

# Configure Firebase
flutterfire configure \
  --project=eureka-square \
  --platforms=ios,android,web \
  --ios-bundle-id=com.infinityriser.eurekasquare \
  --android-package-name=com.infinityriser.eurekasquare

echo ""
echo "✅ Firebase configuration complete!"
echo ""
echo "📋 Next steps:"
echo "  1. Enable Authentication in Firebase Console:"
echo "     - Email/Password"
echo "     - Phone"
echo "     - Google"
echo "     - Apple"
echo ""
echo "  2. Create Firestore database (production mode)"
echo "  3. Setup Storage bucket"
echo "  4. Enable Crashlytics"
echo "  5. Configure Cloud Messaging"
echo ""
echo "  Then run: flutter pub run build_runner build"
echo ""
echo "🎉 Done! Your app is ready to use Firebase!"
echo ""
