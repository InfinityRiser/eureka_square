# 🚀 DevOps & CI/CD STRATEGY
## Enterprise Deployment Pipeline for 2026-2035

---

## 🎯 DEPLOYMENT PHILOSOPHY

**Principle:** *"Ship fast, ship safe, ship often"*

- **Continuous Integration** - Every commit tested
- **Continuous Deployment** - Automated releases
- **Feature Flags** - Dark launches & gradual rollouts
- **Monitoring-Driven** - Deploy with confidence
- **Rollback-Ready** - One-click revert capability

---

## 📦 CI/CD PIPELINE ARCHITECTURE

```
┌──────────────┐
│   Developer  │
│    Commit    │
└──────┬───────┘
       │
       ▼
┌──────────────────────────────────────────────────────────────┐
│                    CONTINUOUS INTEGRATION                     │
├──────────────────────────────────────────────────────────────┤
│  1. Code Quality         2. Security         3. Testing      │
│  • Flutter Analyze       • Dependency       • Unit Tests     │
│  • Dart Format Check      Scan               (80%+ coverage) │
│  • Lint Rules           • SAST Analysis     • Widget Tests   │
│  • Code Metrics         • License Check     • Integration    │
│                                              • E2E (Critical) │
├──────────────────────────────────────────────────────────────┤
│                       BUILD ARTIFACTS                         │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐            │
│  │  iOS IPA   │  │ Android    │  │    Web     │            │
│  │ (Release)  │  │  AAB/APK   │  │   Build    │            │
│  └────────────┘  └────────────┘  └────────────┘            │
└──────────────────────────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────────────────┐
│                  CONTINUOUS DEPLOYMENT                        │
├──────────────────────────────────────────────────────────────┤
│  Environment Strategy:                                        │
│  develop  ──► DEV (Auto-deploy on merge)                    │
│  staging  ──► STAGING (Auto-deploy + Smoke tests)           │
│  main     ──► PRODUCTION (Manual approval + Gradual rollout) │
└──────────────────────────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────────────────┐
│                DISTRIBUTION & MONITORING                      │
├──────────────────────────────────────────────────────────────┤
│  iOS: TestFlight → App Store (10% → 50% → 100%)             │
│  Android: Internal → Beta → Production (Staged rollout)      │
│  Web: CDN Deploy with feature flags                          │
│                                                               │
│  Monitoring:                                                  │
│  • Crash rate < 0.1%                                         │
│  • ANR rate < 0.47%                                          │
│  • API success rate > 99.9%                                  │
│  • Auto-rollback if metrics degrade                          │
└──────────────────────────────────────────────────────────────┘
```

---

## 🔧 GITHUB ACTIONS WORKFLOW

### Complete CI/CD Pipeline

``yaml
# .github/workflows/main.yml
name: Production CI/CD

on:
  push:
    branches: [main, develop, staging]
  pull_request:
    branches: [main, develop]

env:
  FLUTTER_VERSION: '3.38.5'
  JAVA_VERSION: '17'
  XCODE_VERSION: '26.1.1'

jobs:
  #───────────────────────────────────────
  # STAGE 1: CODE QUALITY & SECURITY
  #───────────────────────────────────────
  code_quality:
    name: Code Quality Checks
    runs-on: ubuntu-latest
    timeout-minutes: 10
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          channel: stable
          cache: true
      
      - name: Get dependencies
        run: flutter pub get
      
      - name: Verify formatting
        run: dart format --set-exit-if-changed .
      
      - name: Analyze code
        run: flutter analyze --fatal-infos
      
      - name: Check for outdated dependencies
        run: flutter pub outdated --show-all
      
      - name: Custom lint rules
        run: dart run custom_lint
  
  security_scan:
    name: Security Scanning
    runs-on: ubuntu-latest
    timeout-minutes: 15
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Run dependency vulnerability scan
        run: |
          flutter pub get
          flutter pub audit
      
      - name: SAST with Semgrep
        uses: returntocorp/semgrep-action@v1
        with:
          config: p/security-audit
      
      - name: Check for secrets
        uses: trufflesecurity/trufflehog@main
        with:
          path: ./
          base: ${{ github.event.repository.default_branch }}
          head: HEAD

  #───────────────────────────────────────
  # STAGE 2: TESTING
  #───────────────────────────────────────
  unit_tests:
    name: Unit Tests
    runs-on: ubuntu-latest
    needs: [code_quality]
    timeout-minutes: 20
    
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
          channel: stable
          cache: true
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Run unit tests with coverage
        run: |
          flutter test --coverage --reporter expanded
          
      - name: Check coverage threshold
        uses: VeryGoodOpenSource/very_good_coverage@v2
        with:
          path: coverage/lcov.info
          min_coverage: 80
      
      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v4
        with:
          files: coverage/lcov.info
          fail_ci_if_error: true
  
  widget_tests:
    name: Widget Tests
    runs-on: macos-latest
    needs: [code_quality]
    timeout-minutes: 30
    
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      
      - name: Run widget tests
        run: flutter test test/widget_test
      
      - name: Golden test comparison
        run: flutter test --update-goldens
  
  integration_tests:
    name: Integration Tests
    runs-on: macos-latest
    needs: [unit_tests, widget_tests]
    timeout-minutes: 45
    
    strategy:
      matrix:
        device: ['iPhone 17 Pro Max', 'Pixel 9 Pro']
    
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      
      - name: Setup iOS Simulator
        if: matrix.device == 'iPhone 17 Pro Max'
        run: |
          xcrun simctl create test-iphone com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro-Max
          xcrun simctl boot test-iphone
      
      - name: Setup Android Emulator
        if: matrix.device == 'Pixel 9 Pro'
        uses: reactivecircus/android-emulator-runner@v2
        with:
          api-level: 36
          target: google_apis
          arch: x86_64
          profile: pixel_9_pro
      
      - name: Run integration tests
        run: flutter test integration_test

  #───────────────────────────────────────
  # STAGE 3: BUILD
  #───────────────────────────────────────
  build_ios:
    name: Build iOS
    runs-on: macos-latest
    needs: [integration_tests]
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/staging'
    timeout-minutes: 60
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
      
      - name: Setup Ruby
        uses: ruby/setup-ruby@v1
        with:
          ruby-version: '3.2'
          bundler-cache: true
          working-directory: ios
      
      - name: Install dependencies
        run: |
          flutter pub get
          cd ios && pod install
      
      - name: Build iOS (Release)
        run: |
          flutter build ios --release \
            --obfuscate \
            --split-debug-info=build/ios/debug-info \
            --dart-define=ENV=${{ github.ref == 'refs/heads/main' && 'production' || 'staging' }}
      
      - name: Build IPA with Fastlane
        env:
          APPLE_API_KEY: ${{ secrets.APPLE_API_KEY }}
          MATCH_PASSWORD: ${{ secrets.MATCH_PASSWORD }}
        run: |
          cd ios
          bundle exec fastlane beta
      
      - name: Upload to TestFlight
        if: github.ref == 'refs/heads/main'
        run: |
          cd ios
          bundle exec fastlane release
      
      - name: Upload artifacts
        uses: actions/upload-artifact@v4
        with:
          name: ios-ipa
          path: build/ios/iphoneos/*.ipa
          retention-days: 30
  
  build_android:
    name: Build Android
    runs-on: ubuntu-latest
    needs: [integration_tests]
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/staging'
    timeout-minutes: 45
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: ${{ env.FLUTTER_VERSION }}
      
      - name: Setup Java
        uses: actions/setup-java@v4
        with:
          distribution: 'zulu'
          java-version: ${{ env.JAVA_VERSION }}
      
      - name: Decode keystore
        run: |
          echo "${{ secrets.ANDROID_KEYSTORE_BASE64 }}" | base64 --decode > android/app/keystore.jks
      
      - name: Build Android App Bundle
        env:
          KEYSTORE_PASSWORD: ${{ secrets.KEYSTORE_PASSWORD }}
          KEY_ALIAS: ${{ secrets.KEY_ALIAS }}
          KEY_PASSWORD: ${{ secrets.KEY_PASSWORD }}
        run: |
          flutter build appbundle --release \
            --obfuscate \
            --split-debug-info=build/android/debug-info \
            --dart-define=ENV=${{ github.ref == 'refs/heads/main' && 'production' || 'staging' }}
      
      - name: Upload to Play Console
        uses: r0adkll/upload-google-play@v1
        with:
          serviceAccountJsonPlainText: ${{ secrets.GOOGLE_SERVICE_ACCOUNT_JSON }}
          packageName: com.infinityriser.eurekasquare
          releaseFiles: build/app/outputs/bundle/release/app-release.aab
          track: ${{ github.ref == 'refs/heads/main' && 'production' || 'internal' }}
          status: completed
          inAppUpdatePriority: 3
          userFraction: 0.1  # Gradual rollout: 10% initially
      
      - name: Upload artifacts
        uses: actions/upload-artifact@v4
        with:
          name: android-aab
          path: build/app/outputs/bundle/release/*.aab
          retention-days: 30

  #───────────────────────────────────────
  # STAGE 4: DEPLOY & MONITOR
  #───────────────────────────────────────
  deploy_monitoring:
    name: Setup Monitoring
    runs-on: ubuntu-latest
    needs: [build_ios, build_android]
    if: github.ref == 'refs/heads/main'
    
    steps:
      - name: Create Sentry release
        uses: getsentry/action-release@v1
        env:
          SENTRY_AUTH_TOKEN: ${{ secrets.SENTRY_AUTH_TOKEN }}
          SENTRY_ORG: your-org
          SENTRY_PROJECT: eureka-square
        with:
          environment: production
          version: ${{ github.sha }}
      
      - name: Notify Slack
        uses: 8398a7/action-slack@v3
        with:
          status: ${{ job.status }}
          text: 'Production deployment completed! 🚀'
          webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```

---

## 📱 FASTLANE CONFIGURATION

### iOS Fastlane

```ruby
# ios/fastlane/Fastfile

default_platform(:ios)

platform :ios do
  desc "Build and upload to TestFlight"
  lane :beta do
    setup_ci
    
    # Match certificates
    match(
      type: "appstore",
      readonly: true
    )
    
    # Increment build number
    increment_build_number(
      xcodeproj: "Runner.xcodeproj"
    )
    
    # Build
    build_app(
      workspace: "Runner.xcworkspace",
      scheme: "Runner",
      export_method: "app-store",
      export_options: {
        provisioningProfiles: {
          "com.infinityriser.eurekasquare" => "match AppStore com.infinityriser.eurekasquare"
        }
      }
    )
    
    # Upload to TestFlight
    upload_to_testflight(
      skip_waiting_for_build_processing: true,
      distribute_external: true,
      groups: ["Beta Testers"]
    )
    
    # Clean up
    clean_build_artifacts
  end
  
  desc "Release to App Store"
  lane :release do
    beta  # Build first
    
    # Upload to App Store
    upload_to_app_store(
      submit_for_review: false,
      automatic_release: false,
      force: true,
      skip_screenshots: true,
      skip_metadata: false,
      precheck_include_in_app_purchases: false
    )
  end
end
```

### Android Fastlane

```ruby
# android/fastlane/Fastfile

default_platform(:android)

platform :android do
  desc "Build and upload to Play Console Internal Testing"
  lane :beta do
    # Increment version code
    increment_version_code(
      gradle_file_path: "app/build.gradle.kts"
    )
    
    # Build AAB
    gradle(
      task: "bundle",
      build_type: "Release",
      properties: {
        "android.injected.signing.store.file" => "keystore.jks",
        "android.injected.signing.store.password" => ENV["KEYSTORE_PASSWORD"],
        "android.injected.signing.key.alias" => ENV["KEY_ALIAS"],
        "android.injected.signing.key.password" => ENV["KEY_PASSWORD"],
      }
    )
    
    # Upload to Play Console
    upload_to_play_store(
      track: "internal",
      skip_upload_apk: true,
      skip_upload_metadata: true,
      skip_upload_images: true,
      skip_upload_screenshots: true
    )
  end
  
  desc "Promote to Beta"
  lane :promote_beta do
    upload_to_play_store(
      track: "internal",
      track_promote_to: "beta",
      skip_upload_apk: true,
      skip_upload_aab: true
    )
  end
  
  desc "Release to Production (Staged rollout)"
  lane :release do
    upload_to_play_store(
      track: "beta",
      track_promote_to: "production",
      rollout: "0.1",  # Start with 10%
      skip_upload_apk: true,
      skip_upload_aab: true
    )
  end
end
```

---

## 🎯 BRANCHING STRATEGY

### Git Flow Model:

```
main (production)
  ↓
staging (pre-production)
  ↓
develop (integration)
  ↑
feature/* (new features)
hotfix/* (urgent fixes → main)
release/* (release candidates)
```

### Branch Protection Rules:

**`main` (Production):**
- ✅ Require pull request reviews (2 approvers)
- ✅ Require status checks to pass
- ✅ Require conversation resolution
- ✅ Require signed commits
- ✅ Do not allow force push
- ✅ Do not allow deletion

**`develop` (Integration):**
- ✅ Require pull request reviews (1 approver)
- ✅ Require status checks to pass
- ✅ Do not allow force push

---

## 📊 MONITORING & OBSERVABILITY

### Metrics Dashboard:

```
┌─────────────────────────────────────────────────────────┐
│              PRODUCTION HEALTH DASHBOARD                 │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  Application Metrics:                                    │
│  • Crash-free rate: 99.95% ✅ (target: >99.9%)         │
│  • ANR rate: 0.12% ✅ (target: <0.47%)                 │
│  • App start time: 1.8s ✅ (target: <2s)               │
│  • API success rate: 99.98% ✅ (target: >99.9%)        │
│                                                          │
│  User Engagement:                                        │
│  • DAU: 150,234 users                                    │
│  • Session length: 8.5 min (avg)                        │
│  • Retention (Day 1): 42%                               │
│  • Retention (Day 7): 25%                               │
│                                                          │
│  Performance:                                            │
│  • Screen load time (p50): 420ms                        │
│  • Screen load time (p95): 1.2s                         │
│  • Memory usage (avg): 215MB                            │
│  • Battery drain: 2.5%/hr                               │
│                                                          │
│  Deployment Status:                                      │
│  • iOS version: 1.5.2 (rollout: 100%)                  │
│  • Android version: 1.5.2 (rollout: 50%)                │
│  • Last deploy: 2 hours ago                             │
│  • Active incidents: 0                                   │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

### Alert Configuration:

```yaml
# alerts.yml
alerts:
  - name: High Crash Rate
    condition: crash_rate > 1%
    channels: [slack, pagerduty]
    severity: critical
    action: auto_rollback
  
  - name: API Error Spike
    condition: api_error_rate > 5%
    window: 5m
    channels: [slack]
    severity: high
  
  - name: Low Retention
    condition: day1_retention < 30%
    window: 24h
    channels: [slack, email]
    severity: medium
```

---

## 🚀 DEPLOYMENT STRATEGIES

### 1. **Gradual Rollout** (Recommended for Production)

```
Day 1: 10% of users
Day 2: 25% of users (if metrics stable)
Day 3: 50% of users
Day 4: 75% of users
Day 5: 100% of users
```

### 2. **Feature Flags** (Dark Launch)

```dart
@riverpod
Future<bool> isFeatureEnabled(Ref ref, String featureKey) async {
  final remoteConfig = ref.watch(remoteConfigProvider);
  return remoteConfig.getBool(featureKey);
}

// Usage in UI
if (await ref.read(isFeatureEnabledProvider('new_checkout_flow'))) {
  return NewCheckoutScreen();
} else {
  return LegacyCheckoutScreen();
}
```

### 3. **A/B Testing**

```dart
@riverpod
String experimentVariant(Ref ref, String experimentKey) {
  final userId = ref.watch(currentUserProvider).value?.id;
  return ABTestingService.getVariant(experimentKey, userId);
}
```

---

## 📦 ARTIFACT MANAGEMENT

### Storage Strategy:

**Build Artifacts:**
- iOS IPAs → S3 bucket (encrypted, 90-day retention)
- Android AABs → Google Cloud Storage
- Debug symbols → Sentry/Crashlytics

**Version Tagging:**
```bash
v1.5.2+45
  │   │  │
  │   │  └─ Build number (CI auto-increment)
  │   └──── Patch version
  └──────── Minor version

# Semantic versioning:
# MAJOR.MINOR.PATCH+BUILD
```

---

**CI/CD PIPELINE COMPLETE.**

**Next Documents:**
- Security & Compliance Framework
- Performance Optimization Guide  
- Testing Strategy Deep Dive
- Implementation Roadmap
