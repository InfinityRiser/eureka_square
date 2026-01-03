# 📱 Eureka Square - Enterprise Flutter App

Production-ready mobile application with enterprise-grade authentication, including Google and Apple Sign-In.

## 🎯 Project Overview

A multi-platform Flutter application built with Clean Architecture principles, following best practices from companies like Netflix, Apple, Alibaba, and Google.

## ✨ Features

### Authentication
- ✅ Email & Password Authentication
- ✅ Phone Number (OTP) Authentication  
- ✅ Apple Sign-In (Implementation complete, needs platform configuration)
- ⏳ Google Sign-In (API migration in progress - see `.agent/` docs)
- ✅ Account Linking (Link multiple providers to one account)
- ✅ Secure Token Management
- ✅ Offline Authentication Support

### Architecture
- Clean Architecture (Domain, Data, Presentation layers)
- Riverpod for state management
- Repository pattern
- Use case driven design
- Freezed for immutable models
- FpDart for functional programming

## 🏗️ Architecture

```
lib/
├── app/                    # App configuration
├── core/                   # Core utilities, errors, network
│   ├── auth/
│   ├── error/
│   ├── network/
│   └── storage/
├── features/               # Feature modules
│   └── authentication/
│       ├── data/          # Data sources, repositories, services
│       ├── domain/        # Entities, use cases, repository interfaces
│       └── presentation/  # UI, providers, screens
└── shared/                # Shared widgets and utilities
```

## 📚 Documentation

Comprehensive documentation is available in the `.agent/` directory:

### Key Documents
1. **[SOCIAL_AUTH_ARCHITECTURE.md](.agent/SOCIAL_AUTH_ARCHITECTURE.md)**
   - Complete architectural overview
   - Layer-by-layer design
   - Security considerations
   - Testing strategy

2. **[IMPLEMENTATION_SUMMARY.md](.agent/IMPLEMENTATION_SUMMARY.md)**
   - Current implementation status
   - Code examples and solutions
   - Known issues and fixes
   - Next steps with complete code

3. **[QUICK_START.md](.agent/QUICK_START.md)**
   - Getting started guide
   - Two implementation options
   - Troubleshooting tips
   - Success criteria

4. **[SOCIAL_AUTH_TODO.md](.agent/SOCIAL_AUTH_TODO.md)**
   - Task checklist
   - Priority order
   - Known issues

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10.4 or higher
- Dart 3.0 or higher
- iOS 13.0+ (for Apple Sign-In)
- Android SDK 21+ (for Android support)
- Firebase project configured

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd eureka_square
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run code generation**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Configure Firebase**
   - Add `google-services.json` to `android/app/`
   - Add `GoogleService-Info.plist` to `ios/Runner/`
   - Update `lib/firebase_options.dart`

5. **Run the app**
   ```bash
   flutter run
   ```

## 🔧 Configuration

### Firebase Setup
1. Create a Firebase project at [firebase.google.com](https://firebase.google.com)
2. Enable Authentication providers:
   - Email/Password
   - Phone
   - Google
   - Apple
3. Download and add configuration files
4. Run `flutterfire configure` (optional)

### Google Sign-In Setup
1. Configure OAuth consent screen in Google Cloud Console
2. Create OAuth 2.0 Client IDs (iOS, Android, Web)
3. Add SHA certificates for Android
4. Update Firebase configuration

### Apple Sign-In Setup

#### iOS:
1. Enable "Sign In with Apple" capability in Xcode
2. Create Service ID in Apple Developer Portal
3. Configure redirect URIs
4. Add URL schemes to Info.plist

#### Android/Web:
1. Create Service ID in Apple Developer Portal
2. Configure web authentication
3. Add redirect URIs for your domain

## 📱 Running on Specific Platforms

### iOS
```bash
flutter run -d iPhone
# or
open ios/Runner.xcworkspace  # Then run from Xcode
```

### Android
```bash
flutter run -d android
```

### Web
```bash
flutter run -d chrome
```

## 🧪 Testing

### Run Tests
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test

# Specific test file
flutter test test/path/to/test_file.dart
```

### Code Coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## 🐛 Troubleshooting

### Common Issues

**Build Errors:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

**Google Sign-In Not Working:**
- Verify SHA certificates are added to Firebase Console
- Check that google-services.json is up to date
- Ensure Google Sign-In is enabled in Firebase Console

**Apple Sign-In Not Working:**
- Test on a physical iOS device (doesn't work on simulator)
- Verify "Sign In with Apple" capability is enabled
- Check Service ID configuration in Apple Developer Portal

**Firebase Auth Errors:**
- Verify firebase_options.dart is correctly configured
- Check that authentication methods are enabled
- Ensure platform-specific config files are present

## 📦 Dependencies

### Core Dependencies
- `flutter`: ^3.10.4
- `firebase_core`: ^3.13.0
- `firebase_auth`: ^5.7.0
- `google_sign_in`: ^7.2.0
- `sign_in_with_apple`: ^7.0.1

### State Management
- `flutter_riverpod`: ^3.1.0
- `riverpod_annotation`: ^4.0.0

### Code Generation
- `freezed`: ^3.2.3
- `json_serializable`: ^6.11.2
- `build_runner`: ^2.10.4

### Utilities
- `fpdart`: ^1.2.0
- `dio`: ^5.9.0
- `shared_preferences`: ^2.5.3
- `flutter_secure_storage`: ^9.2.4

See [pubspec.yaml](pubspec.yaml) for complete list.

## 🔐 Security

### Security Features
- ✅ Secure token storage using flutter_secure_storage
- ✅ Certificate pinning for API calls
- ✅ Input validation and sanitization
- ✅ Secure authentication flows
- ✅ HTTPS only communication

### Security Best Practices
- Never commit API keys or secrets
- Use environment variables for sensitive data
- Implement proper error handling (don't leak sensitive info)
- Regular security audits
- Keep dependencies updated

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Code Style
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Run `dart format .` before committing
- Ensure `flutter analyze` passes
- Write tests for new features

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 Team

- **Architecture**: Senior Flutter Architect
- **Development**: Eureka Square Team

## 📞 Support

For issues and questions:
- Check the documentation in `.agent/` directory  
- Review [QUICK_START.md](.agent/QUICK_START.md)
- Create an issue in the repository
- Contact the development team

## 🗺️ Roadmap

### Current Phase (v1.0) - In Progress
- ✅ Clean Architecture setup
- ✅ Firebase integration
- ✅ Email/Password authentication
- ✅ Phone authentication
- ✅ Apple Sign-In implementation
- ⏳ Google Sign-In (7.x API migration)
- ⏳ UI components for social auth

### Next Phase (v1.1) - Planned
- [ ] Biometric authentication
- [ ] Multi-factor authentication (MFA)
- [ ] Account management UI
- [ ] User profile management
- [ ] Password reset flow
- [ ] Email verification flow

### Future (v2.0) - Planned
- [ ] OAuth provider abstraction layer
- [ ] Additional providers (Facebook, Twitter, GitHub)
- [ ] Enterprise SSO (SAML, LDAP)
- [ ] Advanced analytics
- [ ] A/B testing framework

## 📊 Project Status

**Overall Completion**: ~60%

### Feature Status
| Feature | Status | Notes |
|---------|--------|-------|
| Email Auth | ✅ Complete | Fully functional |
| Phone Auth | ✅ Complete | OTP working |
| Apple Sign-In | ⚠️ Needs Config | Code complete |
| Google Sign-In | ⏳ In Progress | API migration needed |
| Account Linking | ✅ Complete | Backend ready |
| UI Components | ⏳ In Progress | Social buttons pending |

### Platform Support
| Platform | Status | Notes |
|----------|--------|-------|
| iOS | ✅ Supported | Requires iOS 13+ |
| Android | ✅ Supported | Min SDK 21 |
| Web | ⏳ Partial | Auth flows ready |
| macOS | ❌ Not Yet | Planned |
| Windows | ❌ Not Yet | Planned |
| Linux | ❌ Not Yet | Planned |

---

**Last Updated**: January 2, 2026  
**Version**: 1.0.0  
**Flutter Version**: 3.10.4  
**Dart Version**: 3.10.4
