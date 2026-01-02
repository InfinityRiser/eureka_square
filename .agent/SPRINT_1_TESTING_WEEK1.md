# 🚀 SPRINT 1: TESTING FOUNDATION
## Week 1 Implementation Guide

**Sprint Goal**: Establish testing infrastructure and achieve 40% code coverage  
**Duration**: 7 days  
**Priority**: 🔴 CRITICAL - Blocks production deployment

---

## 📅 DAY-BY-DAY BREAKDOWN

### **DAY 1: Testing Setup & Configuration**

#### Morning (4 hours)
```bash
# 1. Add testing dependencies
flutter pub add --dev flutter_test sdk:flutter
flutter pub add --dev mocktail
flutter pub add --dev build_runner
flutter pub add --dev mockito

# 2. Add code generation for mocks
flutter pub add --dev mockito_annotations

# 3. Create test directory structure
mkdir -p test/unit/features/authentication
mkdir -p test/unit/core/network
mkdir -p test/widget/features/authentication
mkdir -p test/integration/features/authentication
mkdir -p test/mocks
```

#### Afternoon (4 hours)
```dart
// Create test helpers
// test/test_helpers.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Base mock classes for common dependencies
class MockNavigator extends Mock implements Navigator {}
class MockBuildContext extends Mock implements BuildContext {}

/// Test data builders
class UserBuilder {
  String id = '123';
  String email = 'test@example.com';
  String name = 'Test User';
  
  UserBuilder withId(String id) {
    this.id = id;
    return this;
  }
  
  UserBuilder withEmail(String email) {
    this.email = email;
    return this;
  }
  
  User build() {
    return User(
      id: id,
      email: email,
      name: name,
    );
  }
}

/// Test fixtures
class TestFixtures {
  static final validUser = User(
    id: '123',
    email: 'test@example.com',
    name: 'Test User',
  );
  
  static final loginParams = LoginParams(
    email: 'test@example.com',
    password: 'Password123!',
  );
}
```

**Deliverables**:
- ✅ Testing dependencies installed
- ✅ Test directory structure created
- ✅ Test helpers implemented
- ✅ CI/CD integration prepared

---

### **DAY 2: Unit Tests - Authentication Use Cases**

#### Morning (4 hours)
```dart
// test/unit/features/authentication/login_usecase_test.dart

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LoginUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = LoginUseCase(repository: mockRepository);
    
    // Register fallback values for mocktail
    registerFallbackValue(const LoginParams(
      email: '',
      password: '',
    ));
  });

  group('LoginUseCase', () {
    final tLoginParams = LoginParams(
      email: 'test@example.com',
      password: 'Password123!',
    );
    
    final tUser = User(
      id: '123',
      email: 'test@example.com',
    );

    test('should return User on successful login', () async {
      // Arrange
      when(() => mockRepository.login(any()))
          .thenAnswer((_) async => Right(tUser));

      // Act
      final result = await useCase.call(tLoginParams);

      // Assert
      expect(result, Right(tUser));
      verify(() => mockRepository.login(tLoginParams)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ServerFailure when repository fails', () async {
      // Arrange
      when(() => mockRepository.login(any()))
          .thenAnswer((_) async => const Left(ServerFailure('Login failed')));

      // Act
      final result = await useCase.call(tLoginParams);

      // Assert
      expect(result, const Left(ServerFailure('Login failed')));
      verify(() => mockRepository.login(tLoginParams)).called(1);
    });

    test('should return ValidationFailure for invalid email', () async {
      // Arrange
      final invalidParams = LoginParams(
        email: 'invalid-email',
        password: 'Password123!',
      );

      // Act
      final result = await useCase.call(invalidParams);

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });
  });
}
```

#### Afternoon (4 hours)
```dart
// test/unit/features/authentication/register_usecase_test.dart

void main() {
  late RegisterUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = RegisterUseCase(repository: mockRepository);
  });

  group('RegisterUseCase', () {
    final tRegisterParams = RegisterParams(
      email: 'test@example.com',
      password: 'Password123!',
      name: 'Test User',
    );

    test('should create user and return User on success', () async {
      // Arrange
      final tUser = User(id: '123', email: tRegisterParams.email);
      when(() => mockRepository.register(any()))
          .thenAnswer((_) async => Right(tUser));

      // Act
      final result = await useCase.call(tRegisterParams);

      // Assert
      expect(result, Right(tUser));
      verify(() => mockRepository.register(tRegisterParams)).called(1);
    });

    test('should return EmailAlreadyInUseFailure when email exists', () async {
      // Arrange
      when(() => mockRepository.register(any()))
          .thenAnswer((_) async => 
            const Left(EmailAlreadyInUseFailure('Email already registered')));

      // Act
      final result = await useCase.call(tRegisterParams);

      // Assert
      expect(result, const Left(EmailAlreadyInUseFailure('Email already registered')));
    });
  });
}

// test/unit/features/authentication/logout_usecase_test.dart

void main() {
  late LogoutUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = LogoutUseCase(repository: mockRepository);
  });

  group('LogoutUseCase', () {
    test('should call repository logout', () async {
      // Arrange
      when(() => mockRepository.logout())
          .thenAnswer((_) async => const Right(null));

      // Act
      final result = await useCase.call();

      // Assert
      expect(result, const Right(null));
      verify(() => mockRepository.logout()).called(1);
    });
  });
}
```

**Deliverables**:
- ✅ LoginUseCase tests (100% coverage)
- ✅ RegisterUseCase tests (100% coverage)
- ✅ LogoutUseCase tests (100% coverage)
- ✅ ~15-20 test cases

---

### **DAY 3: Unit Tests - Repository Implementation**

#### Morning (4 hours)
```dart
// test/unit/features/authentication/auth_repository_impl_test.dart

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}
class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}
class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockAuthLocalDataSource mockLocalDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockLocalDataSource = MockAuthLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  group('login', () {
    final tLoginParams = LoginParams(
      email: 'test@example.com',
      password: 'Password123!',
    );
    
    final tUserModel = UserModel(
      id: '123',
      email: 'test@example.com',
    );

    test('should check if device is online', () async {
      // Arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.login(any()))
          .thenAnswer((_) async => tUserModel);
      when(() => mockLocalDataSource.cacheUser(any()))
          .thenAnswer((_) async => {});

      // Act
      await repository.login(tLoginParams);

      // Assert
      verify(() => mockNetworkInfo.isConnected);
    });

    test('should cache user data when login succeeds', () async {
      // Arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.login(any()))
          .thenAnswer((_) async => tUserModel);
      when(() => mockLocalDataSource.cacheUser(any()))
          .thenAnswer((_) async => {});

      // Act
      await repository.login(tLoginParams);

      // Assert
      verify(() => mockRemoteDataSource.login(tLoginParams));
      verify(() => mockLocalDataSource.cacheUser(tUserModel));
    });

    test('should return ServerFailure when remote call fails', () async {
      // Arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.login(any()))
          .thenThrow(ServerException());

      // Act
      final result = await repository.login(tLoginParams);

      // Assert
      expect(result, Left(ServerFailure()));
    });

    test('should return NetworkFailure when device is offline', () async {
      // Arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);

      // Act
      final result = await repository.login(tLoginParams);

      // Assert
      expect(result, Left(NetworkFailure()));
      verifyZeroInteractions(mockRemoteDataSource);
    });
  });
}
```

#### Afternoon (4 hours)
```dart
// Test data sources, validators, and utilities

// test/unit/core/network/network_info_test.dart
// test/unit/core/utils/validators_test.dart
// test/unit/core/utils/formatters_test.dart
```

**Deliverables**:
- ✅ Repository implementation tests (100% coverage)
- ✅ Network info tests
- ✅ Validator tests
- ✅ Formatter tests

---

### **DAY 4-5: Widget Tests - UI Components**

#### Day 4 Morning (4 hours)
```dart
// test/widget/features/authentication/login_screen_test.dart

void main() {
  late MockAuthStateNotifier mockAuthState;

  setUp(() {
    mockAuthState = MockAuthStateNotifier();
  });

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        authStateProvider.overrideWith(() => mockAuthState),
      ],
      child: MaterialApp(
        home: LoginScreen(),
      ),
    );
  }

  group('LoginScreen Widget Tests', () {
    testWidgets('should display all UI elements', (tester) async {
      // Arrange
      when(() => mockAuthState.build())
          .thenReturn(const AsyncData(AuthStatus.unauthenticated()));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('Login'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
    });

    testWidgets('should show error when email is invalid', (tester) async {
      // Arrange
      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      await tester.enterText(
        find.byType(TextFormField).first,
        'invalid-email',
      );
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('should call login when form is valid', (tester) async {
      // Arrange
      when(() => mockAuthState.login(any(), any()))
          .thenAnswer((_) async => {});

      await tester.pumpWidget(createWidgetUnderTest());

      // Act
      await tester.enterText(
        find.byType(TextFormField).first,
        'test@example.com',
      );
      await tester.enterText(
        find.byType(TextFormField).last,
        'Password123!',
      );
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      verify(() => mockAuthState.login('test@example.com', 'Password123!'))
          .called(1);
    });

    testWidgets('should show loading indicator when logging in', (tester) async {
      // Arrange
      when(() => mockAuthState.build())
          .thenReturn(const AsyncLoading());

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
```

#### Day 4 Afternoon (4 hours)
```dart
// test/widget/features/authentication/register_screen_test.dart
// test/widget/shared/widgets/primary_button_test.dart
// test/widget/shared/widgets/text_field_test.dart
```

#### Day 5 (Full day - 8 hours)
```dart
// More widget tests
// test/widget/features/home/home_screen_test.dart
// test/widget/features/profile/profile_screen_test.dart
```

**Deliverables**:
- ✅ Login screen tests (100% UI coverage)
- ✅ Register screen tests (100% UI coverage)
- ✅ Shared widget tests
- ✅ Navigation tests
- ✅ ~25-30 widget test cases

---

### **DAY 6: Integration Tests - User Flows**

```dart
// test/integration/features/authentication/auth_flow_test.dart

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication Flow Integration Tests', () {
    testWidgets('complete sign up flow', (tester) async {
      // Arrange
      await app.main();
      await tester.pumpAndSettle();

      // Act - Navigate to register
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Fill registration form
      await tester.enterText(
        find.byKey(Key('email_field')),
        'newuser@example.com',
      );
      await tester.enterText(
        find.byKey(Key('password_field')),
        'Password123!',
      );
      await tester.enterText(
        find.byKey(Key('name_field')),
        'New User',
      );

      // Submit form
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle(Duration(seconds: 5));

      // Assert - Should be on home screen
      expect(find.text('Welcome'), findsOneWidget);
    });

    testWidgets('complete login flow', (tester) async {
      // Test login with existing user
      await app.main();
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(Key('email_field')),
        'test@example.com',
      );
      await tester.enterText(
        find.byKey(Key('password_field')),
        'Password123!',
      );

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle(Duration(seconds: 5));

      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('logout flow', (tester) async {
      // Test logout functionality
      await app.main();
      await tester.pumpAndSettle();

      // Login first
      await _performLogin(tester);

      // Navigate to profile
      await tester.tap(find.byIcon(Icons.person));
      await tester.pumpAndSettle();

      // Tap logout
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      // Confirm logout
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      // Should be back on login screen
      expect(find.text('Login'), findsOneWidget);
    });
  });
}
```

**Deliverables**:
- ✅ Sign up flow test
- ✅ Login flow test
- ✅ Logout flow test
- ✅ Password reset flow test
- ✅ ~10-15 integration test cases

---

### **DAY 7: Test Coverage & CI Integration**

#### Morning (4 hours)
```bash
# 1. Run all tests and generate coverage
flutter test --coverage

# 2. Generate HTML coverage report
genhtml coverage/lcov.info -o coverage/html

# 3. View coverage report
open coverage/html/index.html

# 4. Analyze coverage
flutter pub global activate coverage
flutter pub global run coverage:test_with_coverage

# Target: 80% line coverage
```

#### Afternoon (4 hours)
```yaml
# .github/workflows/test.yml

name: Run Tests

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.x'
        channel: 'stable'
    
    - name: Install dependencies
      run: flutter pub get
    
    - name: Run analyzer
      run: flutter analyze
    
    - name: Run tests
      run: flutter test --coverage
    
    - name: Upload coverage to Codecov
      uses: codecov/codecov-action@v3
      with:
        files: coverage/lcov.info
        fail_ci_if_error: true
    
    - name: Check coverage threshold
      run: |
        COVERAGE=$(lcov --summary coverage/lcov.info | grep lines | cut -d ' ' -f 4)
        if (( $(echo "$COVERAGE < 80" | bc -l) )); then
          echo "Coverage is below 80%: $COVERAGE"
          exit 1
        fi
```

**Deliverables**:
- ✅ Coverage reports generated
- ✅ CI/CD pipeline configured
- ✅ Coverage threshold enforced (80%)
- ✅ Automated test runs on PR

---

## 📊 WEEK 1 SUCCESS METRICS

### **Test Coverage Target**
```
├── Unit Tests:     40% of codebase
├── Widget Tests:   30% of UI components
├── Integration:    10% of user flows
└── Total:          80% minimum coverage
```

### **Test Count Target**
```
├── Unit Tests:       50-70 tests
├── Widget Tests:     25-35 tests
├── Integration:      10-15 tests
└── Total:            85-120 tests
```

### **CI/CD Metrics**
```
├── Build Time:       <10 minutes
├── Test Time:        <5 minutes
├── Success Rate:     100%
└── Coverage Upload:  Automated
```

---

## 🎯 EXPECTED OUTCOMES

After Week 1, you will have:

1. ✅ **Comprehensive Test Suite**
   - All authentication logic tested
   - Critical UI components covered
   - Key user flows validated

2. ✅ **Automated Testing**
   - CI/CD pipeline running tests
   - Coverage reports generated
   - PRs blocked if tests fail

3. ✅ **Improved Code Quality**
   - Bugs caught before production
   - Regression prevention
   - Safer refactoring

4. ✅ **Development Confidence**
   - Deploy with confidence
   - Faster iteration
   - Better documentation (via tests)

---

## 🚀 NEXT STEPS

**After Week 1, proceed to:**
- Week 2: Error Handling & Crash Reporting
- Week 3: Security Hardening
- Week 4: Performance Optimization

**Testing becomes your safety net for all future development!**

