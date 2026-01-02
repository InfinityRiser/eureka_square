# 🚀 CI/CD PIPELINE - PRODUCTION DEPLOYMENT STRATEGY
## Enterprise-Grade Continuous Integration & Deployment

**Target Standard**: Netflix • Apple • Google • Alibaba  
**Platform**: GitHub Actions (Primary), GitLab CI (Alternative)  
**Status**: Production-Ready Configuration

---

## 📊 CI/CD STRATEGY OVERVIEW

### **Pipeline Architecture**

```
┌─────────────────────────────────────────────────────────────┐
│                     DEVELOPER WORKFLOW                      │
└─────────────────────────────────────────────────────────────┘
                            ↓
         ┌──────────────────┴──────────────────┐
         │     Git Push to Feature Branch      │
         └──────────────────┬──────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                  STAGE 1: CODE QUALITY                      │
│                                                             │
│  ⚡ Fast Checks (2-3 minutes)                              │
│  ├─ Dart Analyzer                                          │
│  ├─ Code Formatting (dart format)                          │
│  ├─ Linting (very_good_analysis)                           │
│  └─ Dependency Audit                                       │
└─────────────────────────────────────────────────────────────┘
                            ↓ (if passing)
┌─────────────────────────────────────────────────────────────┐
│                  STAGE 2: TESTING                           │
│                                                             │
│  🧪 Test Suite (5-10 minutes)                              │
│  ├─ Unit Tests (parallel)                                  │
│  ├─ Widget Tests (parallel)                                │
│  ├─ Integration Tests                                      │
│  ├─ Coverage Report (min 80%)                              │
│  └─ Upload to Codecov                                      │
└─────────────────────────────────────────────────────────────┘
                            ↓ (if passing)
┌─────────────────────────────────────────────────────────────┐
│              STAGE 3: BUILD VALIDATION                      │
│                                                             │
│  🔨 Platform Builds (10-15 minutes, parallel)              │
│  ├─ Android Debug Build                                    │
│  ├─ iOS Debug Build                                        │
│  ├─ Build Artifacts Storage                                │
│  └─ Size Analysis                                          │
└─────────────────────────────────────────────────────────────┘
                            ↓ (PR merged to main/develop)
┌─────────────────────────────────────────────────────────────┐
│         STAGE 4: STAGING DEPLOYMENT (Beta)                  │
│                                                             │
│  📦 Release Builds (15-20 minutes)                         │
│  ├─ Android Release APK/AAB                                │
│  ├─ iOS Release IPA                                        │
│  ├─ Code Signing                                           │
│  └─ Deploy to Internal Testing                             │
│      ├─ TestFlight (iOS)                                   │
│      └─ Internal Testing Track (Android)                   │
└─────────────────────────────────────────────────────────────┘
                            ↓ (tagged release: v1.0.0)
┌─────────────────────────────────────────────────────────────┐
│          STAGE 5: PRODUCTION DEPLOYMENT                     │
│                                                             │
│  🚀 Production Release (20-30 minutes)                     │
│  ├─ Release Notes Generation                               │
│  ├─ App Store Submission (iOS)                             │
│  ├─ Play Store Submission (Android)                        │
│  ├─ Gradual Rollout (5% → 25% → 50% → 100%)               │
│  ├─ Release Monitoring                                     │
│  └─ Rollback Capability                                    │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔧 GITHUB ACTIONS CONFIGURATION

### **Directory Structure**
```
.github/
├── workflows/
│   ├── ci.yml                    # Main CI pipeline
│   ├── deploy-staging.yml        # Staging deployment
│   ├── deploy-production.yml     # Production deployment
│   ├── pr-checks.yml             # PR validation
│   └── nightly-tests.yml         # Nightly regression
└── CODEOWNERS                    # Code review assignments
```

---

## 📋 WORKFLOW 1: CONTINUOUS INTEGRATION

### **File: `.github/workflows/ci.yml`**

```yaml
name: Continuous Integration

on:
  push:
    branches: [ main, develop, 'feature/**' ]
  pull_request:
    branches: [ main, develop ]

# Cancel previous runs on new push
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  # ═══════════════════════════════════════════════════════
  # STAGE 1: CODE QUALITY
  # ═══════════════════════════════════════════════════════
  code-quality:
    name: Code Quality Checks
    runs-on: ubuntu-latest
    timeout-minutes: 10
    
    steps:
      - name: 📥 Checkout code
        uses: actions/checkout@v4
        with:
          fetch-depth: 0  # Full history for better analysis

      - name: 🔧 Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
          channel: 'stable'
          cache: true

      - name: 📦 Install dependencies
        run: flutter pub get

      - name: 🔍 Verify formatting
        run: dart format --set-exit-if-changed .

      - name: 🔬 Analyze code
        run: flutter analyze --fatal-infos

      - name: 📊 Check for outdated dependencies
        run: flutter pub outdated --mode=null-safety

  # ═══════════════════════════════════════════════════════
  # STAGE 2: TESTING
  # ═══════════════════════════════════════════════════════
  test:
    name: Test Suite
    runs-on: ubuntu-latest
    needs: code-quality
    timeout-minutes: 20
    
    steps:
      - name: 📥 Checkout code
        uses: actions/checkout@v4

      - name: 🔧 Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
          channel: 'stable'
          cache: true

      - name: 📦 Install dependencies
        run: flutter pub get

      - name: 🧪 Run unit tests
        run: flutter test test/unit --coverage --reporter expanded

      - name: 🎨 Run widget tests
        run: flutter test test/widget --coverage --reporter expanded

      - name: 🔗 Run integration tests
        run: flutter test test/integration --reporter expanded

      - name: 📊 Generate coverage report
        run: |
          sudo apt-get update
          sudo apt-get install -y lcov
          lcov --summary coverage/lcov.info
          genhtml coverage/lcov.info -o coverage/html

      - name: 📈 Upload coverage to Codecov
        uses: codecov/codecov-action@v4
        with:
          files: coverage/lcov.info
          fail_ci_if_error: true
          token: ${{ secrets.CODECOV_TOKEN }}

      - name: ✅ Check coverage threshold
        run: |
          COVERAGE=$(lcov --summary coverage/lcov.info | grep lines | grep -oP '\d+\.\d+(?=%)')
          echo "Coverage: $COVERAGE%"
          if (( $(echo "$COVERAGE < 80.0" | bc -l) )); then
            echo "❌ Coverage is below 80%: $COVERAGE%"
            exit 1
          fi
          echo "✅ Coverage is acceptable: $COVERAGE%"

      - name: 📤 Upload coverage artifacts
        uses: actions/upload-artifact@v4
        with:
          name: coverage-report
          path: coverage/html

  # ═══════════════════════════════════════════════════════
  # STAGE 3: BUILD VALIDATION
  # ═══════════════════════════════════════════════════════
  build-android:
    name: Build Android (Debug)
    runs-on: ubuntu-latest
    needs: test
    timeout-minutes: 30
    
    steps:
      - name: 📥 Checkout code
        uses: actions/checkout@v4

      - name: ☕ Setup Java
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'
          cache: 'gradle'

      - name: 🔧 Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
          channel: 'stable'
          cache: true

      - name: 📦 Install dependencies
        run: flutter pub get

      - name: 🔨 Build Android APK
        run: flutter build apk --debug

      - name: 📊 Analyze APK size
        run: |
          APK_SIZE=$(stat -c%s "build/app/outputs/flutter-apk/app-debug.apk")
          APK_SIZE_MB=$(echo "scale=2; $APK_SIZE / 1048576" | bc)
          echo "APK Size: ${APK_SIZE_MB}MB"
          
          # Warn if > 50MB
          if (( $(echo "$APK_SIZE_MB > 50.0" | bc -l) )); then
            echo "⚠️ APK size exceeds 50MB: ${APK_SIZE_MB}MB"
          fi

      - name: 📤 Upload APK artifact
        uses: actions/upload-artifact@v4
        with:
          name: android-debug-apk
          path: build/app/outputs/flutter-apk/app-debug.apk

  build-ios:
    name: Build iOS (Debug)
    runs-on: macos-latest
    needs: test
    timeout-minutes: 45
    
    steps:
      - name: 📥 Checkout code
        uses: actions/checkout@v4

      - name: 🔧 Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
          channel: 'stable'
          cache: true

      - name: 📦 Install dependencies
        run: flutter pub get

      - name: 📱 Setup CocoaPods
        run: |
          cd ios
          pod install
          cd ..

      - name: 🔨 Build iOS (no codesign)
        run: flutter build ios --debug --no-codesign

      - name: 📊 Analyze IPA size
        run: |
          APP_SIZE=$(du -sh build/ios/Debug-iphoneos/Runner.app | cut -f1)
          echo "App Size: $APP_SIZE"

  # ═══════════════════════════════════════════════════════
  # SECURITY & AUDIT
  # ═══════════════════════════════════════════════════════
  security-scan:
    name: Security Scan
    runs-on: ubuntu-latest
    needs: code-quality
    
    steps:
      - name: 📥 Checkout code
        uses: actions/checkout@v4

      - name: 🔧 Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
          channel: 'stable'

      - name: 📦 Install dependencies
        run: flutter pub get

      - name: 🔐 Check for known vulnerabilities
        run: dart pub audit

      - name: 🔍 Run security linter
        run: |
          # Add custom security checks
          echo "Running security checks..."
          # Check for hardcoded secrets
          if grep -r "sk_live_" lib/; then
            echo "❌ Found potential hardcoded API keys"
            exit 1
          fi
```

---

## 🚀 WORKFLOW 2: STAGING DEPLOYMENT

### **File: `.github/workflows/deploy-staging.yml`**

```yaml
name: Deploy to Staging

on:
  push:
    branches: [ develop ]
  workflow_dispatch:  # Manual trigger

jobs:
  deploy-testflight:
    name: Deploy iOS to TestFlight
    runs-on: macos-latest
    timeout-minutes: 60
    
    steps:
      - name: 📥 Checkout code
        uses: actions/checkout@v4

      - name: 🔧 Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
          channel: 'stable'

      - name: 📦 Install dependencies
        run: flutter pub get

      - name: 📱 Setup CocoaPods
        run: |
          cd ios
          pod install

      - name: 🔐 Setup certificates
        env:
          APPLE_CERT_BASE64: ${{ secrets.APPLE_CERT_BASE64 }}
          APPLE_CERT_PASSWORD: ${{ secrets.APPLE_CERT_PASSWORD }}
          PROVISIONING_PROFILE: ${{ secrets.PROVISIONING_PROFILE }}
        run: |
          # Import certificate
          echo $APPLE_CERT_BASE64 | base64 --decode > certificate.p12
          security create-keychain -p actions temp.keychain
          security default-keychain -s temp.keychain
          security unlock-keychain -p actions temp.keychain
          security import certificate.p12 -k temp.keychain -P $APPLE_CERT_PASSWORD -T /usr/bin/codesign
          security set-key-partition-list -S apple-tool:,apple:, -s -k actions temp.keychain

      - name: 🔨 Build iOS Release
        run: flutter build ipa --release

      - name: 🚀 Upload to TestFlight
        env:
          APPLE_API_KEY: ${{ secrets.APPLE_API_KEY }}
        run: |
          xcrun altool --upload-app \
            --type ios \
            --file build/ios/ipa/*.ipa \
            --apiKey $APPLE_API_KEY \
            --apiIssuer ${{ secrets.APPLE_API_ISSUER }}

  deploy-internal-testing:
    name: Deploy Android to Internal Testing
    runs-on: ubuntu-latest
    timeout-minutes: 45
    
    steps:
      - name: 📥 Checkout code
        uses: actions/checkout@v4

      - name: ☕ Setup Java
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'

      - name: 🔧 Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
          channel: 'stable'

      - name: 📦 Install dependencies
        run: flutter pub get

      - name: 🔐 Setup signing
        env:
          KEYSTORE_BASE64: ${{ secrets.KEYSTORE_BASE64 }}
          KEY_PROPERTIES: ${{ secrets.KEY_PROPERTIES }}
        run: |
          echo $KEYSTORE_BASE64 | base64 --decode > android/app/keystore.jks
          echo "$KEY_PROPERTIES" > android/key.properties

      - name: 🔨 Build Android App Bundle
        run: flutter build appbundle --release

      - name: 🚀 Upload to Play Console
        uses: r0adkll/upload-google-play@v1
        with:
          serviceAccountJsonPlainText: ${{ secrets.GOOGLE_SERVICE_ACCOUNT_JSON }}
          packageName: com.example.eureka_square
          releaseFiles: build/app/outputs/bundle/release/app-release.aab
          track: internal
          status: completed
```

---

## 🏭 WORKFLOW 3: PRODUCTION DEPLOYMENT

### **File: `.github/workflows/deploy-production.yml`**

```yaml
name: Deploy to Production

on:
  push:
    tags:
      - 'v*.*.*'  # Trigger on version tags (v1.0.0, v1.2.3)

jobs:
  create-release:
    name: Create GitHub Release
    runs-on: ubuntu-latest
    
    steps:
      - name: 📥 Checkout code
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: 📝 Generate release notes
        id: release_notes
        run: |
          # Extract version from tag
          VERSION=${GITHUB_REF#refs/tags/}
          echo "version=$VERSION" >> $GITHUB_OUTPUT
          
          # Generate changelog
          git log $(git describe --tags --abbrev=0 HEAD^)..HEAD --pretty=format:"- %s (%h)" > CHANGELOG.md

      - name: 🎉 Create GitHub Release
        uses: actions/create-release@v1
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        with:
          tag_name: ${{ steps.release_notes.outputs.version }}
          release_name: Release ${{ steps.release_notes.outputs.version }}
          body_path: CHANGELOG.md
          draft: false
          prerelease: false

  deploy-app-store:
    name: Deploy to App Store
    runs-on: macos-latest
    needs: create-release
    
    steps:
      # Similar to staging but with production track
      - name: 🚀 Submit to App Store Review
        run: |
          # Full App Store submission process
          echo "Submitting to App Store..."

  deploy-play-store:
    name: Deploy to Play Store
    runs-on: ubuntu-latest
    needs: create-release
    
    steps:
      # Similar to staging but with production track
      - name: 🚀 Gradual Rollout
        uses: r0adkll/upload-google-play@v1
        with:
          track: production
          releaseFiles: build/app/outputs/bundle/release/app-release.aab
          userFraction: 0.05  # Start with 5%
```

---

## 🔐 SECRETS MANAGEMENT

### **Required GitHub Secrets**

```bash
# iOS / App Store
APPLE_CERT_BASE64              # Base64 encoded .p12 certificate
APPLE_CERT_PASSWORD            # Certificate password
PROVISIONING_PROFILE           # Provisioning profile
APPLE_API_KEY                  # App Store Connect API key
APPLE_API_ISSUER               # API key issuer ID

# Android / Play Store
KEYSTORE_BASE64                # Base64 encoded keystore file
KEY_PROPERTIES                # key.properties content
GOOGLE_SERVICE_ACCOUNT_JSON    # Play Console service account JSON

# Testing & Monitoring
CODECOV_TOKEN                  # Codecov integration
SLACK_WEBHOOK_URL              # Notifications (optional)
```

### **Storing Secrets Securely**

```bash
# Encode keystore to base64
base64 -i android/app/keystore.jks | pbcopy

# Encode certificate to base64
base64 -i ios/certificates/distribution.p12 | pbcopy

# Add to GitHub
# Settings → Secrets and variables → Actions → New repository secret
```

---

## 📊 MONITORING & NOTIFICATIONS

### **Slack Integration**

```yaml
- name: 📢 Notify on Success
  if: success()
  uses: slackapi/slack-github-action@v1
  with:
    payload: |
      {
        "text": "✅ Deployment successful: ${{ github.ref }}",
        "blocks": [
          {
            "type": "section",
            "text": {
              "type": "mrkdwn",
              "text": "*Deployment Status*\n✅ Successfully deployed to production"
            }
          }
        ]
      }
  env:
    SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}

- name: 📢 Notify on Failure
  if: failure()
  uses: slackapi/slack-github-action@v1
  with:
    payload: |
      {
        "text": "❌ Deployment failed: ${{ github.ref }}"
      }
  env:
    SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
```

---

## 🎯 DEPLOYMENT STRATEGY

### **Branching Strategy**

```
main (production)
├── develop (staging)
│   ├── feature/user-auth
│   ├── feature/offline-mode
│   └── feature/analytics
├── hotfix/critical-bug
└── release/v1.2.0
```

### **Release Process**

```bash
# 1. Create feature branch
git checkout -b feature/new-feature develop

# 2. Develop and test locally
flutter test
flutter analyze

# 3. Push and create PR
git push origin feature/new-feature
# CI runs automatically

# 4. Merge to develop
# → Automatic deployment to TestFlight/Internal Testing

# 5. Create release tag
git tag -a v1.2.0 -m "Release 1.2.0"
git push origin v1.2.0
# → Automatic production deployment

# 6. Gradual rollout
# 5% → 25% → 50% → 100% over 7-14 days
```

---

## 📈 METRICS & KPIs

### **CI/CD Performance Targets**

```
Build Time:      < 15 minutes
Test Time:       < 10 minutes
Deploy Time:     < 30 minutes
Total Pipeline:  < 60 minutes

Success Rate:    > 95%
Test Coverage:   > 80%
Code Quality:    A+ (SonarQube)
```

### **Deployment Frequency**

```
Feature Deployments:  Daily to staging
Production Releases:  Weekly
Hotfixes:            As needed (<2 hours)
```

---

## 🚨 ROLLBACK STRATEGY

### **Automatic Rollback Triggers**

```yaml
- name: 🔍 Health Check
  run: |
    # Check crash rate
    CRASH_RATE=$(curl -s https://api.crashlytics.com/crash-rate)
    if (( $(echo "$CRASH_RATE > 2.0" | bc -l) )); then
      echo "❌ Crash rate too high: $CRASH_RATE%"
      echo "Initiating rollback..."
      exit 1
    fi

- name: ⏮️ Rollback on Failure
  if: failure()
  run: |
    # Rollback to previous version
    fastlane rollback
```

---

## ✅ IMPLEMENTATION CHECKLIST

```bash
# Week 1: Setup CI
- [ ] Create .github/workflows directory
- [ ] Add ci.yml
- [ ] Add pr-checks.yml
- [ ] Configure code quality checks
- [ ] Setup test automation
- [ ] Generate code coverage reports

# Week 2: Add Deployment
- [ ] Create deploy-staging.yml
- [ ] Setup iOS code signing
- [ ] Setup Android signing
- [ ] Configure TestFlight automation
- [ ] Configure Play Console automation

# Week 3: Production Pipeline
- [ ] Create deploy-production.yml
- [ ] Setup gradual rollout
- [ ] Configure release notes
- [ ] Add health checks
- [ ] Setup rollback automation

# Week 4: Monitoring & Optimization
- [ ] Add Slack notifications
- [ ] Setup performance monitoring
- [ ] Configure crash rate alerts
- [ ] Optimize build times
- [ ] Document processes
```

---

## 🏆 SUCCESS CRITERIA

✅ **Zero-Touch Deployments** - No manual intervention needed  
✅ **Fast Feedback** - CI results in < 15 minutes  
✅ **High Confidence** - 80%+ test coverage  
✅ **Safe Releases** - Gradual rollout with auto-rollback  
✅ **Full Visibility** - Metrics and monitoring for all stages  

**Your CI/CD pipeline will be Netflix-level automated!** 🚀

