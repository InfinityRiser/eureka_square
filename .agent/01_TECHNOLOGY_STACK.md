# 🚀 TECHNOLOGY STACK & DECISIONS
## Enterprise Flutter Stack for 2026-2035

---

## 📦 CORE DEPENDENCIES & JUSTIFICATION

### State Management & Architecture

```yaml
dependencies:
  # State Management - Riverpod 3.x
  flutter_riverpod: ^3.0.0           # ✅ Next-gen state management
  riverpod_annotation: ^3.0.0        # ✅ Code generation for providers
  
dev_dependencies:
  riverpod_generator: ^3.0.0         # ✅ Build-time code generation
  riverpod_lint: ^3.0.0              # ✅ Lint rules for best practices
```

**Why Riverpod:**
- Compile-time safety vs runtime Provider errors
- No BuildContext dependency enablestrue modularity
- Superior testability with easy mocking
- Built-in async support (FutureProvider, StreamProvider)
- DevTools integration for state inspection
- Family & AutoDispose for advanced patterns
- Active development, backed by Google Developer Expert

---

### Navigation & Routing

```yaml
dependencies:
  go_router: ^14.0.0                 # ✅ Declarative routing
  
  # Deep linking support baked in
  # URL-based navigation perfect for web
  # Type-safe route parameters
```

**Why go_router:**
- Official Flutter team recommendation
- Deep linking & universal links built-in
- Nested navigation support
- Redirect logic for auth guards
- Web URL support for multi-platform
- Better than auto_route for long-term maintenance

**Router Configuration:**
```dart
@riverpod
GoRouter appRouter(Ref ref) {
  final authState = ref.watch(authStateProvider);
  
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull?.isAuthenticated ?? false;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');
      
      if (!isAuthenticated && !isAuthRoute) {
        return '/auth/login';
      }
      
      if (isAuthenticated && isAuthRoute) {
        return '/home';
      }
      
      return null; // No redirect
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth',
        routes: [
          GoRoute(
            path: 'login',
            builder: (context, state) => const LoginScreen(),
          ),
          GoRoute(
            path: 'register',
            builder: (context, state) => const RegisterScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'profile/:userId',
            builder: (context, state) => ProfileScreen(
              userId: state.pathParameters['userId']!,
            ),
          ),
        ],
      ),
    ],
  );
}
```

---

### Networking Stack

```yaml
dependencies:
  dio: ^5.4.0                        # ✅ Best HTTP client for Flutter
  retrofit: ^4.0.0                   # ✅ Type-safe REST API client
  retrofit_generator: ^8.0.0         # ✅ Code generation
  
  # Supporting packages
  connectivity_plus: ^6.0.0          # Network status
  internet_connection_checker_plus: ^2.0.0  # Actual connectivity
```

**Why Dio + Retrofit:**
- Interceptor support (auth, logging, retry, cache)
- Request cancellation & timeout handling
- FormData & file upload support
- Certificate pinning capability
- HTTP/2 & HTTP/3 support
- Retrofit provides type-safe API definitions

**API Service Example:**
```dart
@RestApi(baseUrl: "https://api.example.com/")
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;
  
  @GET("/users/{id}")
  Future<UserResponse> getUser(@Path("id") String id);
  
  @POST("/auth/login")
  Future<AuthResponse> login(@Body() LoginRequest request);
  
  @GET("/products")
  Future<PaginatedResponse<Product>> getProducts(
    @Query("page") int page,
    @Query("limit") int limit,
  );
  
  @PATCH("/users/{id}")
  Future<UserResponse> updateUser(
    @Path("id") String id,
    @Body() UpdateUserRequest request,
  );
  
  @DELETE("/users/{id}")
  Future<void> deleteUser(@Path("id") String id);
}
```

---

### Local Storage & Database

```yaml
dependencies:
  # SQLite - Primary database 
  drift: ^2.16.0                     # ✅ Type-safe SQL database
  sqlite3_flutter_libs: ^0.5.0       # ✅ SQLite platform bindings
  path_provider: ^2.1.0              # ✅ File system paths
  path: ^1.9.0                       # ✅ Path manipulation
  
  # Key-Value Storage
  hive: ^2.2.3                       # ✅ Fast NoSQL database
  hive_flutter: ^1.1.0               # ✅ Flutter integration
  
  # Secure Storage
  flutter_secure_storage: ^9.0.0     # ✅ Keychain/Keystore access
  
  # Shared Preferences
  shared_preferences: ^2.2.0         # ✅ Simple key-value store

dev_dependencies:
  drift_dev: ^2.16.0                 # ✅ Code generation
  build_runner: ^2.4.0               # ✅ Build tool
```

**Why This Storage Stack:**

**Drift (SQLite):**  
- Type-safe queries at compile time
- Automatic query generation
- Migration support
- Complex queries with joins
- Offline-first apps
- 10x better than sqflite for maintainability

**Hive:**  
- Blazing fast (written in pure Dart)
- No native dependencies
- Lazy loading for efficiency
- Encryption support
- Perfect for app settings & cache

**Flutter Secure Storage:**  
- Platform-specific secure storage
- iOS: Keychain
- Android: Keystore
- Critical for tokens, keys, sensitive data

**Storage Decision Tree:**
```
┌─ Sensitive Data (tokens, keys) ──────► flutter_secure_storage
├─ Structured Data (users, posts) ─────► Drift (SQLite)
├─ Simple Preferences (theme, lang) ───►shared_preferences
├─ Cache (API responses) ──────────────► Hive
└─ Large Files (images, videos) ───────► File System (path_provider)
```

---

### Immutable Models & Code Generation

```yaml
dependencies:
  freezed_annotation: ^2.4.0         # ✅ Immutable models
  json_annotation: ^4.9.0            # ✅ JSON serialization
  
dev_dependencies:
  freezed: ^2.5.0                    # ✅ Code generation
  json_serializable: ^6.8.0          # ✅ JSON codegen
  build_runner: ^2.4.0               # ✅ Build tool
```

**Why Freezed:**
- Immutability by default → fewer bugs
- Union types for state modeling
- CopyWith method generation
- Equality & hashCode auto-generated
- JSON serialization integration
- Pattern matching support

**Model Example:**
```dart
@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String displayName,
    String? photoUrl,
    @Default(false) bool isEmailVerified,
    required DateTime createdAt,
  }) = _User;
  
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

// Union type for API responses
@freezed
class ApiResult<T> with _$ApiResult<T> {
  const factory ApiResult.success(T data) = Success<T>;
  const factory ApiResult.error(Failure failure) = Error<T>;
  const factory ApiResult.loading() = Loading<T>;
}
```

---

### Firebase Stack

```yaml
dependencies:
  # Core
  firebase_core: ^3.0.0              # ✅ Firebase initialization 
  
  # Authentication
  firebase_auth: ^5.0.0              # ✅ User authentication
  google_sign_in: ^6.2.0             # ✅ Google OAuth
  sign_in_with_apple: ^6.0.0         # ✅ Apple Sign-In
  
  # Database & Storage
  cloud_firestore: ^5.0.0            # ✅ NoSQL database
  firebase_storage: ^12.0.0          # ✅ File storage
  
  # Monitoring & Analytics
  firebase_crashlytics: ^4.0.0       # ✅ Crash reporting
  firebase_analytics: ^11.0.0        # ✅ User analytics (when compatible)
  firebase_performance: ^0.10.0      # ✅ Performance monitoring
  
  # Messaging & Config
  firebase_messaging: ^15.0.0        # ✅ Push notifications
  firebase_remote_config: ^5.0.0     # ✅ Remote configuration
  firebase_dynamic_links: ^6.0.0     # ✅ Deep linking
```

**Firebase Strategy:**
- Use as backend-as-a-service for MVP
- Migrate critical paths to custom backend for scale
- Keep: Auth, Crashlytics, Analytics, Remote Config
- Migrate: Firestore → PostgreSQL for complex queries

---

### UI & Design

```yaml
dependencies:
  # Material Design
  material_color_utilities: ^0.11.0  # ✅ Material 3 colors
  
  # Fonts & Icons
  google_fonts: ^6.0.0               # ✅ Custom fonts
  flutter_svg: ^2.0.0                # ✅ SVG support
  
  # Images
  cached_network_image: ^3.3.0       # ✅ Image caching & loading
  image_picker: ^1.0.0               # ✅ Camera & gallery
  
  # Animations
  flutter_animate: ^4.5.0            # ✅ Declarative animations
  lottie: ^3.0.0                     # ✅ Lottie animations
  rive: ^0.13.0                      # ✅ Rive animations
  
  # UI Utilities
  shimmer: ^3.0.0                    # ✅ Skeleton screens
  pull_to_refresh: ^2.0.0            # ✅ Pull-to-refresh
  flutter_slidable: ^3.0.0           # ✅ Swipe actions
```

---

### Testing Stack

```yaml
dev_dependencies:
  # Unit & Widget Testing
  flutter_test:
    sdk: flutter
  mockito: ^5.4.0                    # ✅ Mocking
  mocktail: ^1.0.0                   # ✅ Alternative mocking
  
  # Integration Testing
  integration_test:
    sdk: flutter
  patrol: ^3.0.0                     # ✅ Better E2E tests
  
  # Golden Tests
  golden_toolkit: ^0.15.0            # ✅ Screenshot testing
  
  # Coverage
  coverage: ^1.7.0                   # ✅ Code coverage
  
  # Performance Testing
  flutter_driver:
    sdk: flutter
```

---

### DevOps & Monitoring

```yaml
dependencies:
  # Error Tracking
  sentry_flutter: ^8.0.0             # ✅ Error monitoring
  
  # Analytics (Multi-provider)
  amplitude_flutter: ^4.0.0          # ✅ Product analytics
  mixpanel_flutter: ^2.0.0           # ✅ User analytics
  
  # APM
  datadog_flutter_plugin: ^3.0.0     # ✅ Application monitoring
  new_relic_mobile: ^1.0.0           # ✅ Performance monitoring
  
  # Feature Flags
  launchdarkly_flutter_client_sdk: ^4.0.0  # ✅ Feature flags
  optimizely_flutter_sdk: ^2.0.0     # ✅ A/B testing
  
  # Version & Updates
  package_info_plus: ^8.0.0          # ✅ App version info
  upgrader: ^10.0.0                  # ✅ In-app update prompts
```

---

### Utilities & Helpers

```yaml
dependencies:
  # Functional Programming
  fpdart: ^1.1.0                     # ✅ Either, Option types
  
  # Date & Time
  timezone: ^0.9.0                   # ✅ Timezone handling
  intl: ^0.19.0                      # ✅ Internationalization
  
  # UUID & Crypto
  uuid: ^4.0.0                       # ✅ UUID generation
  crypto: ^3.0.0                     # ✅ Hashing
  encrypt: ^5.0.0                    # ✅ Encryption
  
  # Validators
  email_validator: ^2.1.0            # ✅ Email validation
  phone_number: ^2.0.0               # ✅ Phone validation
  
  # Permissions
  permission_handler: ^11.0.0        # ✅ Runtime permissions
  
  # Background Tasks
  workmanager: ^0.5.0                # ✅ Background jobs
  
  # QR & Barcodes
  mobile_scanner: ^5.0.0             # ✅ QR/Barcode scanning
  qr_flutter: ^4.1.0                 # ✅ QR generation
  
  # Biometrics
  local_auth: ^2.2.0                 # ✅ Fingerprint/Face ID
  
  # WebView
  webview_flutter: ^4.0.0            # ✅ In-app browser
  
  # Video
  video_player: ^2.8.0               # ✅ Video playback
  chewie: ^1.7.0                     # ✅ Video player UI
  
  # PDF
  pdf: ^3.10.0                       # ✅ PDF generation
  printing: ^5.12.0                  # ✅ Printing support
```

---

## 🏗️ BACKEND SERVICES STACK

### Primary Backend: **Supabase** (2026+ Recommended)

**Why Supabase over Firebase:**

✅ **PostgreSQL** - Real RDBMS with complex queries  
✅ **Open Source** - No vendor lock-in  
✅ **Self-hostable** - Full control when needed  
✅ **Real-time subscriptions** - Like Firebase but better  
✅ **Row-level security** - Built-in authorization  
✅ **Storage** - S3-compatible object storage  
✅ **Edge Functions** - Deno-based serverless  
✅ **Cost-effective** - Generous free tier  

```dart
// Supabase setup
final supabase = Supabase.instance.client;

// Authentication
final authResponse = await supabase.auth.signInWithPassword(
  email: email,
  password: password,
);

// Database queries
final users = await supabase
    .from('users')
    .select()
    .eq('status', 'active')
    .order('created_at', ascending: false)
    .limit(10);

// Real-time subscriptions
final subscription = supabase
    .from('messages')
    .stream(primaryKey: ['id'])
    .listen((List<Map<String, dynamic>> data) {
      // Handle real-time updates
    });

// Storage
final storageResponse = await supabase.storage
    .from('avatars')
    .upload('public/avatar.png', file);
```

### Alternative: **Custom Backend with Node.js/NestJS**

For full control:
- **NestJS** (TypeScript) - Enterprise Node.js framework
- **PostgreSQL** - Primary database
- **Redis** - Caching & sessions
- **MinIO** - S3-compatible object storage
- **RabbitMQ** - Message queue
- **Docker** - Containerization
- **Kubernetes** - Orchestration

---

## ☁️ CLOUD INFRASTRUCTURE

### Production Setup:

**Hosting:** AWS / Google Cloud / Azure

```yaml
Infrastructure:
  Compute:
    - ECS Fargate (serverless containers)
    - Lambda (serverless functions)
  
  Database:
    - RDS PostgreSQL (managed database)
    - ElastiCache Redis (caching)
  
  Storage:
    - S3 (object storage)
    - CloudFront (CDN)
  
  Monitoring:
    - CloudWatch (logs & metrics)
    - X-Ray (distributed tracing)
  
  Security:
    - WAF (web application firewall)
    - Certificate Manager (SSL/TLS)
    - Secrets Manager (credentials)
```

---

## 🔄 CI/CD PIPELINE

### GitHub Actions + Fastlane + CodeMagic

```yaml
# .github/workflows/ci.yml
name: CI/CD Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.38.x'
          channel: 'stable'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Run tests
        run: flutter test --coverage
      
      - name: Upload coverage
        uses: codecov/codecov-action@v4
        with:
          files: coverage/lcov.info
  
  build_ios:
    needs: test
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      
      - name: Build iOS
        run: |
          flutter build ios --release --no-codesign
          cd ios
          bundle install
          bundle exec fastlane beta
  
  build_android:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      
      - name: Build Android
        run: |
          flutter build appbundle --release
          cd android
          bundle exec fastlane beta
```

---

## 📊 ANALYTICS PROVIDERS

### Multi-Provider Strategy:

1. **Firebase Analytics** - Basic free analytics
2. **Amplitude** - Product analytics & cohorts
3. **Mixpanel** - User journey analysis
4. **PostHog** - Open-source alternative
5. **Custom Events** - Backend analytics

**Event Tracking:**
```dart
@singleton
class AnalyticsService {
  void trackEvent(AnalyticsEvent event) {
    // Send to all providers
    _firebaseAnalytics.logEvent(event.name, event.parameters);
    _amplitude.track(event.name, event.properties);
    _mixpanel.track(event.name, event.properties);
    
    // Custom backend
    _apiService.logEvent(event.toJson());
  }
}
```

---

## 🔒 AUTHENTICATION STACK

```dart
/// Multi-provider authentication
enum AuthProvider {
  email,
  google,
  apple,
  facebook,
  phone,
  anonymous,
}

@singleton
class AuthService {
  Future<User> signIn(AuthProvider provider, Map<String, dynamic> credentials) {
    switch (provider) {
      case Auth Provider.email:
        return _emailSignIn(credentials);
      case AuthProvider.google:
        return _googleSignIn();
      case AuthProvider.apple:
        return _appleSignIn();
      case AuthProvider.phone:
        return _phoneSignIn(credentials);
      // ...
    }
  }
}
```

---

**TECHNOLOGY DECISIONS COMPLETE.**

**Next Documents:**
- DevOps & Deployment Strategy
- Security & Compliance Framework
- Performance Optimization Guide
- Implementation Roadmap
