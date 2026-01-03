# 🔐 Platform Configuration Guide - Social Authentication

## Table of Contents
1. [Firebase Console Setup](#firebase-console-setup)
2. [iOS Configuration](#ios-configuration)
3. [Android Configuration](#android-configuration)
4. [Apple Developer Setup](#apple-developer-setup)
5. [Testing Checklist](#testing-checklist)

---

## Firebase Console Setup

### 1. Enable Sign-In Methods

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **eureka_square**
3. Navigate to **Authentication** → **Sign-in method**
4. Enable the following providers:

#### Google Sign-In
- Click "Google"
- Toggle "Enable"
- Enter project support email
- Click "Save"

#### Apple Sign-In
- Click "Apple"
- Toggle "Enable"
- You'll configure the Service ID later
- Click "Save"

---

## iOS Configuration

### Step 1: OAuth Client ID (Google)

1. In Firebase Console → **Project Settings** → **General**
2. Scroll to "Your apps" → Select iOS app
3. Download **GoogleService-Info.plist** (if you haven't already)
4. Note the `REVERSED_CLIENT_ID` value

### Step 2: Xcode Configuration

1. Open your project in Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Add GoogleService-Info.plist**:
   - Drag `GoogleService-Info.plist` into `Runner` folder
   - ✅ Check "Copy items if needed"
   - ✅ Check "Runner" target

3. **Configure URL Schemes**:
   - Select **Runner** → **Info** tab
   - Expand **URL Types**
   - Click **+** to add URL scheme
   - **Identifier**: `com.googleusercontent.apps.REVERSED_CLIENT_ID`
   - **URL Schemes**: Paste the `REVERSED_CLIENT_ID` from GoogleService-Info.plist

### Step 3: Sign In with Apple

1. In Xcode:
   - Select **Runner** target
   - Go to **Signing & Capabilities**
   - Click **+ Capability**
   - Add **Sign In with Apple**

2. Update `Info.plist`:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
       <dict>
           <key>CFBundleTypeRole</key>
           <string>Editor</string>
           <key>CFBundleURLSchemes</key>
           <array>
               <string>YOUR_REVERSED_CLIENT_ID_HERE</string>
           </array>
       </dict>
   </array>
   ```

### Step 4: Update Runner Entitlements

File: `ios/Runner/Runner.entitlements`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.applesignin</key>
    <array>
        <string>Default</string>
    </array>
</dict>
</plist>
```

---

## Android Configuration

### Step 1: Generate SHA Certificates

```bash
cd android

# Debug certificate
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

# Release certificate (if you have one)
keytool -list -v -keystore your-release-key.jks -alias your-key-alias
```

Copy the **SHA-1** and **SHA-256** fingerprints.

### Step 2: Add SHA Certificates to Firebase

1. Firebase Console → **Project Settings**
2. Select your Android app
3. Scroll to **SHA certificate fingerprints**
4. Click **Add fingerprint**
5. Paste SHA-1 andSHA-256 (add both)
6. Click **Save**

### Step 3: Download google-services.json

1. In Firebase Console, click **Download google-services.json**
2. Replace `android/app/google-services.json` with the new file

### Step 4: Verify android/app/build.gradle

Ensure these are present:

```gradle
dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-auth'
    implementation 'com.google.android.gms:play-services-auth:20.7.0'
}

apply plugin: 'com.google.gms.google-services'
```

---

## Apple Developer Setup

### Step 1: Create Service ID

1. Go to [Apple Developer Portal](https://developer.apple.com/account/)
2. Navigate to **Certificates, Identifiers & Profiles**
3. Click **Identifiers** → **+** button
4. Select **Services IDs** → Continue
5. Enter:
   - **Description**: Eureka Square Sign In
   - **Identifier**: `com.yourcompany.eurekasquare.signin`
6. Click **Continue** → **Register**

### Step 2: Configure Sign In with Apple

1. Select your newly created Service ID
2. Check **Sign In with Apple**
3. Click **Configure**
4. **Primary App ID**: Select your app's Bundle ID
5. **Web Domain**: Your Firebase project domain
6. **Return URLs**: Add Firebase callback URL
   ```
   https://YOUR_PROJECT_ID.firebaseapp.com/__/auth/handler
   ```
7. Click **Save** → **Continue** → **Save**

### Step 3: Add Service ID to Firebase

1. Firebase Console → **Authentication** → **Sign-in method**
2. Click **Apple**
3. Add your Service ID: `com.yourcompany.eurekasquare.signin`
4. Click **Save**

### Step 4: App ID Configuration

1. In Apple Developer Portal → **Identifiers**
2. Select your App ID
3. Check **Sign In with Apple**
4. Click **Edit**
5. Select **Enable as primary App ID**
6. Click **Save**

---

## Testing Checklist

### Pre-Flight Checks

- [ ] Firebase Google & Apple auth enabled
- [ ] iOS GoogleService-Info.plist added to Xcode
- [ ] iOS URL schemes configured
- [ ] iOS "Sign In with Appple" capability added
- [ ] Android SHA certificates added to Firebase
- [ ] Android google-services.json updated
- [ ] Apple Service ID created and configured
- [ ] Firebase callback URLs added to Apple Developer

### Test on Real Devices

#### Google Sign-In Test
```bash
# iOS
flutter run -d YOUR_IPHONE_ID

# Android
flutter run -d YOUR_ANDROID_ID
```

1. [ ] Click "Google" button
2. [ ] Google account picker appears
3. [ ] Select account
4. [ ] Successful sign-in
5. [ ] User redirected to home screen

#### Apple Sign-In Test (iOS only)
1. [ ] Click "Apple" button
2. [ ] Face ID / Touch ID prompt
3. [ ] Apple account selection
4. [ ] Choose to share/hide email
5. [ ] Successful sign-in
6. [ ] User redirected to home screen

### Production Checklist

Before releasing:

- [ ] Test on multiple iOS versions (14+)
- [ ] Test on multiple Android versions (API 21+)
- [ ] Test account linking (sign in with email, then link Google/Apple)
- [ ] Test sign-out and sign back in
- [ ] Verify error handling (cancelled sign-in, network errors)
- [ ] Check analytics tracking
- [ ] Verify tokens are securely stored
- [ ] Test on TestFlight (iOS)
- [ ] Test on Internal Testing track (Android)

---

## Troubleshooting

### Google Sign-In Issues

**Error: "API not enabled"**
- Solution: Enable Google Sign-In API in Google Cloud Console

**Error: "Error 10"**
- Solution: SHA certificate mismatch. Regenerate and re-add to Firebase

**iOS: No account picker**
- Solution: Check URL Schemes and GoogleService-Info.plist

### Apple Sign-In Issues

**Error: "Invalid client"**
- Solution: Verify Service ID in Firebase matches Apple Developer Portal

**iOS: Capability missing**
- Solution: Add "Sign In with Apple" capability in Xcode

**Button not appearing**
- Solution: Apple Sign-In only works on iOS 13+ and macOS 10.15+

---

## Quick Reference

### Firebase Project Info
- **Project ID**: `YOUR_PROJECT_ID`
- **iOS Bundle ID**: `com.yourcompany.eurekasquare`
- **Android Package**: `com.yourcompany.eurekasquare`

### Important Files
- iOS: `ios/Runner/GoogleService-Info.plist`
- iOS: `ios/Runner/Info.plist`
- iOS: `ios/Runner/Runner.entitlements`
- Android: `android/app/google-services.json`
- Android: `android/app/build.gradle`

### Support Links
- [Firebase Auth Docs](https://firebase.google.com/docs/auth)
- [Google Sign-In Flutter](https://pub.dev/packages/google_sign_in)
- [Apple Sign-In Flutter](https://pub.dev/packages/sign_in_with_apple)
- [Firebase Console](https://console.firebase.google.com/)
- [Apple Developer](https://developer.apple.com/)

---

**Last Updated**: 2026-01-02  
**Status**: Production-Ready ✅
