# 🚀 CI/CD Workflows

This directory contains automated workflows for continuous integration and deployment.

## 📋 Workflows

### 1. **CI (ci.yml)** - Continuous Integration
**Triggers**: Push to main/develop/feature branches, Pull Requests  
**Duration**: ~15-20 minutes  

**Stages**:
1. ✅ Code Quality (formatting, linting)
2. 🧪 Testing (unit, widget, integration)
3. 🔨 Build Validation (Android + iOS)

**Success Criteria**:
- All tests pass
- Code coverage > 40% (target: 80%)
- No linting errors
- Builds succeed

### 2. **PR Checks (pr-checks.yml)** - Pull Request Validation  
**Triggers**: PR opened/updated  
**Duration**: ~2-3 minutes  

**Checks**:
- PR title follows conventional commits
- PR description provided
- No hardcoded secrets
- File count reasonable
- Labels assigned

---

## 🔧 Setup Instructions

### **Step 1: Enable GitHub Actions**
1. Go to your repository settings
2. Navigate to Actions → General
3. Enable "Allow all actions and reusable workflows"

### **Step 2: Add Secrets** (For deployment workflows)
Go to Settings → Secrets and variables → Actions

**iOS Deployment**:
```
APPLE_CERT_BASE64              # Base64 encoded certificate
APPLE_CERT_PASSWORD            # Certificate password
PROVISIONING_PROFILE           # Provisioning profile
APPLE_API_KEY                  # App Store Connect API key
```

**Android Deployment**:
```
KEYSTORE_BASE64                # Base64 encoded keystore
KEY_PROPERTIES                # key.properties content
GOOGLE_SERVICE_ACCOUNT_JSON    # Play Console service account
```

**Optional**:
```
CODECOV_TOKEN                  # For coverage reports
SLACK_WEBHOOK_URL              # For notifications
```

### **Step 3: First Run**
Push any change to trigger the workflow:
```bash
git add .
git commit -m "feat: enable CI/CD pipeline"
git push origin develop
```

---

## 📊 Monitoring

### **View Workflow Status**
- Repository → Actions tab
- Click on a workflow run to see details
- Download artifacts (APKs, coverage reports)

### **Badges** (Add to README.md)
```markdown
![CI](https://github.com/YOUR_USERNAME/eureka_square/workflows/Continuous%20Integration/badge.svg)
[![codecov](https://codecov.io/gh/YOUR_USERNAME/eureka_square/branch/main/graph/badge.svg)](https://codecov.io/gh/YOUR_USERNAME/eureka_square)
```

---

## 🎯 Best Practices

### **Branch Strategy**
```
main           → Production (protected)
develop        → Staging (auto-deploy to TestFlight/Internal)
feature/*      → Development (CI only)
hotfix/*       → Critical fixes (fast-track to production)
```

### **Commit Messages**
Follow [Conventional Commits](https://www.conventionalcommits.org/):
```
feat: add user authentication
fix: resolve login crash on iOS
docs: update README with CI/CD info
test: add unit tests for auth service
```

### **PR Guidelines**
- Keep PRs small (<300 lines)
- Add descriptive title and description
- Assign appropriate labels
- Link related issues
- Wait for CI to pass before merging

---

## 🚨 Troubleshooting

### **Build Fails on CI but Works Locally**
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter test

# Check Flutter version matches CI
flutter --version  # Should be 3.24.x
```

### **Coverage Below Threshold**
```bash
# Run tests locally with coverage
flutter test --coverage

# View coverage report
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### **iOS Build Fails**
```bash
# Clean CocoaPods
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..

# Rebuild
flutter build ios --debug --no-codesign
```

---

## 📈 Performance Targets

```
Code Quality:     < 3 min
Test Suite:       < 10 min
Android Build:    < 15 min
iOS Build:        < 20 min
Total Pipeline:   < 30 min
```

---

## 🔄 Planned Enhancements

- [ ] Deployment to TestFlight (deploy-staging.yml)
- [ ] Deployment to Play Console (deploy-staging.yml)
- [ ] Production deployment (deploy-production.yml)
- [ ] Automated screenshot testing
- [ ] Performance regression testing
- [ ] Security vulnerability scanning
- [ ] Slack/Discord notifications

---

## 📚 Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Flutter CI/CD Best Practices](https://docs.flutter.dev/deployment/cd)
- [Codecov Documentation](https://docs.codecov.com/)

---

**Your CI/CD pipeline is ready!** 🎉

Every push and PR will now be automatically tested and validated.

