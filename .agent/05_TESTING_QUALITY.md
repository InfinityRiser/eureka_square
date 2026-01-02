# 🧪 TESTING & CODE QUALITY FRAMEWORK
## Enterprise Testing Strategy for 2026-2035

**Target Standards**: Netflix • Apple • Google • Alibaba  
**Coverage Target**: 80%+ Code Coverage  
**Quality Gate**: Zero Critical Bugs

---

## 📊 TESTING PYRAMID STRATEGY

```
                    ┌─────────────┐
                    │    E2E      │  5-10%  │ Critical user journeys
                    │   Tests     │         │ Patrol / Integration
                    ├─────────────┤
                   ││  Integration ││ 15-20% │ Feature integration
                   ││    Tests    ││         │ Cross-module flows
                  ├───────────────┤
                 ││  Widget Tests  ││ 25-30% │ UI component behavior
                 ││               ││         │ State + rendering
                ├─────────────────┤
               ││   Unit Tests     ││ 40-50% │ Business logic
               ││                  ││         │ Pure functions
              └───────────────────┘

RATIO: 50% Unit : 30% Widget : 15% Integration : 5% E2E
```

---

## 🔬 UNIT TESTING

### Strategy: Test Business Logic in Isolation

**Coverage Requirements:**
- Domain Layer: **100%** (Use Cases, Entities)
- Data Layer: **90%** (Repositories, Data Sources)
- Presentation Layer: **80%** (Providers, ViewModels)
- Core Layer: **95%** (Network, Storage, Utils)

### Use Case Testing Pattern:

```dart
// test/features/authentication/domain/usecases/login_usecase_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LoginUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = LoginUseCase(repository: mockRepository);
  });

  setUpAll(() {
    registerFallbackValue(const LoginParams(email: '', password: ''));
  });

  group('LoginUseCase', () {
    const tEmail = 'test@example.com';
    const tPassword = 'Password123!';
    const tParams = LoginParams(email: tEmail, password: tPassword);
    final tUser = User(
      id: '123',
      email: tEmail,
      displayName: 'Test User',
      createdAt: DateTime.now(),
    );

    test('should return User when login is successful', () async {
      // Arrange
      when(() => mockRepository.login(any()))
          .thenAnswer((_) async => Right(tUser));

      // Act
      final result = await useCase(tParams);

      // Assert
      expect(result, Right(tUser));
      verify(() => mockRepository.login(tParams)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ServerFailure when login fails', () async {
      // Arrange
      const failure = Failure.serverError(
        message: 'Invalid credentials',
        statusCode: 401,
      );
      when(() => mockRepository.login(any()))
          .thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase(tParams);

      // Assert
      expect(result, const Left(failure));
      verify(() => mockRepository.login(tParams)).called(1);
    });

    test('should return ValidationFailure for invalid email', () async {
      // Arrange
      const invalidParams = LoginParams(email: 'invalid', password: tPassword);

      // Act
      final result = await useCase(invalidParams);

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('should return NetworkFailure when offline', () async {
      // Arrange
      when(() => mockRepository.login(any()))
          .thenAnswer((_) async => const Left(Failure.networkError()));

      // Act
      final result = await useCase(tParams);

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<NetworkFailure>()),
        (_) => fail('Expected failure'),
      );
    });
  });
}
```

### Repository Testing Pattern:

```dart
// test/features/authentication/data/repositories/auth_repository_impl_test.dart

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
    test('should check if device is online', () async {
      // Arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.login(any()))
          .thenAnswer((_) async => tUserModel);
      when(() => mockLocalDataSource.cacheUser(any()))
          .thenAnswer((_) async {});

      // Act
      await repository.login(tLoginParams);

      // Assert
      verify(() => mockNetworkInfo.isConnected).called(1);
    });

    group('device is online', () {
      setUp(() {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      });

      test('should return remote data and cache locally', () async {
        // Arrange
        when(() => mockRemoteDataSource.login(any()))
            .thenAnswer((_) async => tUserModel);
        when(() => mockLocalDataSource.cacheUser(any()))
            .thenAnswer((_) async {});

        // Act
        final result = await repository.login(tLoginParams);

        // Assert
        expect(result, Right(tUserModel.toEntity()));
        verify(() => mockRemoteDataSource.login(tLoginParams)).called(1);
        verify(() => mockLocalDataSource.cacheUser(tUserModel)).called(1);
      });
    });

    group('device is offline', () {
      setUp(() {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      });

      test('should return NetworkFailure when offline', () async {
        // Act
        final result = await repository.login(tLoginParams);

        // Assert
        expect(result, const Left(Failure.networkError()));
        verifyZeroInteractions(mockRemoteDataSource);
      });
    });
  });
}
```

---

## 🎨 WIDGET TESTING

### Strategy: Test UI Components with State Interactions

```dart
// test/features/authentication/presentation/screens/login_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthNotifier extends Mock implements AuthNotifier {}

void main() {
  late MockAuthNotifier mockAuthNotifier;

  setUp(() {
    mockAuthNotifier = MockAuthNotifier();
  });

  Widget createTestWidget() {
    return ProviderScope(
      overrides: [
        authStateProvider.overrideWith(() => mockAuthNotifier),
      ],
      child: const MaterialApp(
        home: LoginScreen(),
      ),
    );
  }

  group('LoginScreen', () {
    testWidgets('should render email and password fields', (tester) async {
      // Arrange
      when(() => mockAuthNotifier.build()).thenReturn(const AsyncData(null));

      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
    });

    testWidgets('should show validation error for empty email', (tester) async {
      // Arrange
      when(() => mockAuthNotifier.build()).thenReturn(const AsyncData(null));
      await tester.pumpWidget(createTestWidget());

      // Act - Tap login without entering email
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('should show loading indicator when logging in', (tester) async {
      // Arrange
      when(() => mockAuthNotifier.build()).thenReturn(const AsyncLoading());
      
      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should show error snackbar on login failure', (tester) async {
      // Arrange
      when(() => mockAuthNotifier.build()).thenReturn(
        AsyncError(const Failure.serverError(message: 'Invalid credentials'), StackTrace.empty),
      );

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Invalid credentials'), findsOneWidget);
    });

    testWidgets('should call login when form is valid', (tester) async {
      // Arrange
      when(() => mockAuthNotifier.build()).thenReturn(const AsyncData(null));
      when(() => mockAuthNotifier.login(any(), any()))
          .thenAnswer((_) async {});
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.enterText(
        find.byKey(const Key('email_field')),
        'test@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'Password123!',
      );
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      verify(() => mockAuthNotifier.login('test@example.com', 'Password123!'))
          .called(1);
    });

    testWidgets('should navigate to register screen', (tester) async {
      // Arrange
      when(() => mockAuthNotifier.build()).thenReturn(const AsyncData(null));
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      // Assert - Check navigation occurred
      // (Would need proper router setup for full test)
    });
  });
}
```

### Golden Testing for UI Consistency:

```dart
// test/shared/widgets/buttons/primary_button_golden_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';

void main() {
  group('PrimaryButton Golden Tests', () {
    testGoldens('PrimaryButton - all states', (tester) async {
      final builder = GoldenBuilder.grid(
        columns: 2,
        widthToHeightRatio: 3,
      )
        ..addScenario(
          'Default',
          PrimaryButton(
            text: 'Continue',
            onPressed: () {},
          ),
        )
        ..addScenario(
          'Disabled',
          const PrimaryButton(
            text: 'Continue',
            onPressed: null,
          ),
        )
        ..addScenario(
          'Loading',
          PrimaryButton(
            text: 'Continue',
            onPressed: () {},
            isLoading: true,
          ),
        )
        ..addScenario(
          'With Icon',
          PrimaryButton(
            text: 'Continue',
            onPressed: () {},
            icon: Icons.arrow_forward,
          ),
        );

      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: materialAppWrapper(theme: AppTheme.light),
      );

      await screenMatchesGolden(tester, 'primary_button_states');
    });

    testGoldens('PrimaryButton - dark theme', (tester) async {
      await tester.pumpWidgetBuilder(
        PrimaryButton(
          text: 'Dark Theme Button',
          onPressed: () {},
        ),
        wrapper: materialAppWrapper(theme: AppTheme.dark),
      );

      await screenMatchesGolden(tester, 'primary_button_dark');
    });
  });
}
```

---

## 🔗 INTEGRATION TESTING

### Strategy: Test Feature Flows End-to-End

```dart
// integration_test/authentication_flow_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:eureka_square/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication Flow', () {
    testWidgets('Complete login flow', (tester) async {
      // Start app
      app.main();
      await tester.pumpAndSettle();

      // Should start at login screen
      expect(find.text('Welcome Back'), findsOneWidget);

      // Enter credentials
      await tester.enterText(
        find.byKey(const Key('email_field')),
        'test@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'TestPassword123!',
      );

      // Tap login button
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should navigate to home screen
      expect(find.text('Home'), findsOneWidget);

      // Verify user is logged in
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Registration flow with email verification', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to registration
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      // Fill registration form
      await tester.enterText(
        find.byKey(const Key('name_field')),
        'Test User',
      );
      await tester.enterText(
        find.byKey(const Key('email_field')),
        'newuser@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'SecurePassword123!',
      );
      await tester.enterText(
        find.byKey(const Key('confirm_password_field')),
        'SecurePassword123!',
      );

      // Accept terms
      await tester.tap(find.byType(Checkbox));

      // Submit
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should show verification screen
      expect(find.text('Verify Your Email'), findsOneWidget);
    });

    testWidgets('Password reset flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to forgot password
      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();

      // Enter email
      await tester.enterText(
        find.byKey(const Key('email_field')),
        'test@example.com',
      );

      // Submit
      await tester.tap(find.byKey(const Key('reset_button')));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Should show success message
      expect(find.text('Reset link sent'), findsOneWidget);
    });
  });
}
```

### Patrol E2E Testing (Advanced):

```dart
// integration_test/patrol/checkout_flow_test.dart

import 'package:patrol/patrol.dart';

void main() {
  patrolTest('Complete checkout flow', ($) async {
    await $.pumpWidgetAndSettle(const MyApp());

    // Login first
    await $.native.tap(Selector(text: 'Login'));
    await $.native.enterText(
      Selector(resourceId: 'email_field'),
      text: 'test@example.com',
    );
    await $.native.enterText(
      Selector(resourceId: 'password_field'),
      text: 'Password123!',
    );
    await $.native.tap(Selector(text: 'Sign In'));
    await $.pumpAndSettle();

    // Navigate to product
    await $.tap(find.text('Products'));
    await $.pumpAndSettle();
    await $.tap(find.byKey(const Key('product_1')));
    await $.pumpAndSettle();

    // Add to cart
    await $.tap(find.text('Add to Cart'));
    await $.pumpAndSettle();

    // Go to checkout
    await $.tap(find.byIcon(Icons.shopping_cart));
    await $.pumpAndSettle();
    await $.tap(find.text('Checkout'));
    await $.pumpAndSettle();

    // Fill shipping info
    await $.enterText(find.byKey(const Key('address_field')), '123 Main St');
    await $.enterText(find.byKey(const Key('city_field')), 'San Francisco');
    await $.tap(find.text('Continue'));
    await $.pumpAndSettle();

    // Payment
    await $.tap(find.text('Pay Now'));
    await $.pumpAndSettle(timeout: const Duration(seconds: 10));

    // Verify success
    expect(find.text('Order Confirmed'), findsOneWidget);
  });
}
```

---

## 📏 CODE QUALITY STANDARDS

### Linting Configuration:

```yaml
# analysis_options.yaml

include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "**/*.gr.dart"
    - "lib/generated/**"
    - "build/**"
  
  errors:
    invalid_annotation_target: ignore
    deprecated_member_use_from_same_package: ignore
  
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true

linter:
  rules:
    # Error Prevention
    - always_declare_return_types
    - always_require_non_null_named_parameters
    - annotate_overrides
    - avoid_dynamic_calls
    - avoid_empty_else
    - avoid_print
    - avoid_relative_lib_imports
    - avoid_returning_null_for_future
    - avoid_slow_async_io
    - avoid_type_to_string
    - avoid_types_as_parameter_names
    - avoid_web_libraries_in_flutter
    - cancel_subscriptions
    - close_sinks
    - comment_references
    - control_flow_in_finally
    - empty_statements
    - hash_and_equals
    - literal_only_boolean_expressions
    - no_adjacent_strings_in_list
    - no_duplicate_case_values
    - no_logic_in_create_state
    - prefer_void_to_null
    - throw_in_finally
    - unnecessary_statements
    - unrelated_type_equality_checks
    - use_key_in_widget_constructors
    - valid_regexps

    # Style
    - always_put_control_body_on_new_line
    - avoid_bool_literals_in_conditional_expressions
    - avoid_catches_without_on_clauses
    - avoid_catching_errors
    - avoid_classes_with_only_static_members
    - avoid_double_and_int_checks
    - avoid_equals_and_hash_code_on_mutable_classes
    - avoid_escaping_inner_quotes
    - avoid_field_initializers_in_const_classes
    - avoid_final_parameters
    - avoid_implementing_value_types
    - avoid_js_rounded_ints
    - avoid_multiple_declarations_per_line
    - avoid_positional_boolean_parameters
    - avoid_private_typedef_functions
    - avoid_redundant_argument_values
    - avoid_returning_null
    - avoid_returning_this
    - avoid_setters_without_getters
    - avoid_types_on_closure_parameters
    - avoid_unnecessary_containers
    - avoid_unused_constructor_parameters
    - avoid_void_async
    - cascade_invocations
    - cast_nullable_to_non_nullable
    - conditional_uri_does_not_exist
    - deprecated_consistency
    - directives_ordering
    - do_not_use_environment
    - eol_at_end_of_file
    - exhaustive_cases
    - file_names
    - flutter_style_todos
    - join_return_with_assignment
    - leading_newlines_in_multiline_strings
    - library_private_types_in_public_api
    - lines_longer_than_80_chars
    - missing_whitespace_between_adjacent_strings
    - no_leading_underscores_for_library_prefixes
    - no_leading_underscores_for_local_identifiers
    - no_runtimeType_toString
    - noop_primitive_operations
    - null_check_on_nullable_type_parameter
    - null_closures
    - omit_local_variable_types
    - one_member_abstracts
    - only_throw_errors
    - package_api_docs
    - parameter_assignments
    - prefer_asserts_in_initializer_lists
    - prefer_asserts_with_message
    - prefer_conditional_assignment
    - prefer_const_constructors
    - prefer_const_constructors_in_immutables
    - prefer_const_declarations
    - prefer_const_literals_to_create_immutables
    - prefer_constructors_over_static_methods
    - prefer_expression_function_bodies
    - prefer_final_fields
    - prefer_final_in_for_each
    - prefer_final_locals
    - prefer_foreach
    - prefer_function_declarations_over_variables
    - prefer_if_elements_to_conditional_expressions
    - prefer_if_null_operators
    - prefer_initializing_formals
    - prefer_inlined_adds
    - prefer_int_literals
    - prefer_interpolation_to_compose_strings
    - prefer_is_empty
    - prefer_is_not_empty
    - prefer_is_not_operator
    - prefer_iterable_whereType
    - prefer_mixin
    - prefer_null_aware_method_calls
    - prefer_null_aware_operators
    - prefer_single_quotes
    - prefer_spread_collections
    - prefer_typing_uninitialized_variables
    - provide_deprecation_message
    - public_member_api_docs
    - require_trailing_commas
    - sized_box_for_whitespace
    - sized_box_shrink_expand
    - sort_child_properties_last
    - sort_constructors_first
    - sort_unnamed_constructors_first
    - tighten_type_of_initializing_formals
    - type_annotate_public_apis
    - unawaited_futures
    - unnecessary_await_in_return
    - unnecessary_brace_in_string_interps
    - unnecessary_const
    - unnecessary_constructor_name
    - unnecessary_getters_setters
    - unnecessary_lambdas
    - unnecessary_late
    - unnecessary_new
    - unnecessary_null_aware_assignments
    - unnecessary_null_aware_operator_on_extension_on_nullable
    - unnecessary_null_checks
    - unnecessary_null_in_if_null_operators
    - unnecessary_nullable_for_final_variable_declarations
    - unnecessary_overrides
    - unnecessary_parenthesis
    - unnecessary_raw_strings
    - unnecessary_string_escapes
    - unnecessary_string_interpolations
    - unnecessary_this
    - unnecessary_to_list_in_spreads
    - unreachable_from_main
    - use_colored_box
    - use_decorated_box
    - use_enums
    - use_full_hex_values_for_flutter_colors
    - use_function_type_syntax_for_parameters
    - use_if_null_to_convert_nulls_to_bools
    - use_is_even_rather_than_modulo
    - use_late_for_private_fields_and_variables
    - use_named_constants
    - use_raw_strings
    - use_rethrow_when_possible
    - use_setters_to_change_properties
    - use_string_buffers
    - use_super_parameters
    - use_test_throws_matchers
    - use_to_and_as_if_applicable
```

### Code Metrics (DCM):

```yaml
# dcm.yaml - Dart Code Metrics configuration

dart_code_metrics:
  anti-patterns:
    - long-method
    - long-parameter-list
  
  metrics:
    cyclomatic-complexity: 10
    halstead-volume: 150
    lines-of-code: 100
    maintainability-index: 50
    maximum-nesting-level: 5
    number-of-methods: 10
    number-of-parameters: 4
    source-lines-of-code: 50
    technical-debt:
      threshold: 1
      todo-cost: 4
      ignore-cost: 8
      ignore-for-file-cost: 16
      as-dynamic-cost: 16
      deprecated-annotations-cost: 2
      file-nullsafety-migration-cost: 2
      unit-type: "hours"
    weight-of-class: 0.33
  
  metrics-exclude:
    - test/**
    - "**/*.g.dart"
    - "**/*.freezed.dart"
  
  rules:
    - avoid-banned-imports
    - avoid-cascade-after-if-null
    - avoid-collection-methods-with-unrelated-types
    - avoid-double-slash-imports
    - avoid-duplicate-exports
    - avoid-dynamic
    - avoid-global-state
    - avoid-ignoring-return-values
    - avoid-late-keyword
    - avoid-missing-enum-constant-in-map
    - avoid-nested-conditional-expressions
    - avoid-non-ascii-symbols
    - avoid-non-null-assertion
    - avoid-passing-async-when-sync-expected
    - avoid-redundant-async
    - avoid-throw-in-catch-block
    - avoid-top-level-members-in-tests
    - avoid-unnecessary-conditionals
    - avoid-unnecessary-type-assertions
    - avoid-unnecessary-type-casts
    - avoid-unrelated-type-assertions
    - avoid-unused-parameters
    - binary-expression-operand-order
    - double-literal-format
    - format-comment
    - member-ordering
    - newline-before-return
    - no-boolean-literal-compare
    - no-empty-block
    - no-equal-arguments
    - no-equal-then-else
    - no-magic-number
    - no-object-declaration
    - prefer-async-await
    - prefer-commenting-analyzer-ignores
    - prefer-conditional-expressions
    - prefer-correct-identifier-length
    - prefer-correct-type-name
    - prefer-enums-by-name
    - prefer-first
    - prefer-immediate-return
    - prefer-iterable-of
    - prefer-last
    - prefer-match-file-name
    - prefer-moving-to-variable
    - prefer-trailing-comma
```

---

## 🚦 QUALITY GATES

### Pre-Commit Hooks (lefthook):

```yaml
# lefthook.yml

pre-commit:
  parallel: true
  commands:
    format:
      glob: "*.dart"
      run: dart format --set-exit-if-changed {staged_files}
    
    analyze:
      glob: "*.dart"
      run: flutter analyze {staged_files}
    
    lint:
      glob: "*.dart"
      run: dart run dart_code_metrics:metrics analyze lib
    
    test:
      run: flutter test --coverage --coverage-path=coverage/lcov.info

pre-push:
  commands:
    full-test:
      run: flutter test --coverage
    
    check-coverage:
      run: |
        dart run coverage:format_coverage \
          --lcov \
          --in=coverage \
          --out=coverage/lcov.info \
          --report-on=lib
        
        # Check minimum coverage threshold (80%)
        COVERAGE=$(dart run coverage:coverage_check coverage/lcov.info --min 80)
        if [ $? -ne 0 ]; then
          echo "Coverage is below 80%"
          exit 1
        fi
```

### Pull Request Checklist:

```markdown
## PR Checklist

### Code Quality
- [ ] All tests pass (`flutter test`)
- [ ] No lint warnings (`flutter analyze`)
- [ ] Code coverage maintained (≥80%)
- [ ] No TODO comments (or tracked in issue)
- [ ] Documentation updated if needed

### Testing
- [ ] Unit tests for business logic
- [ ] Widget tests for UI components
- [ ] Integration tests for new flows
- [ ] Golden tests updated if UI changed

### Security
- [ ] No hardcoded secrets
- [ ] Input validation implemented
- [ ] Error messages don't leak sensitive info

### Performance
- [ ] No unnecessary rebuilds
- [ ] Large lists use ListView.builder
- [ ] Images optimized and cached
- [ ] No blocking operations on main thread

### Accessibility
- [ ] Semantic labels added
- [ ] Color contrast verified
- [ ] Touch targets ≥48x48
```

---

## 📈 COVERAGE REPORTING

### Coverage Configuration:

```yaml
# .github/workflows/coverage.yml

name: Code Coverage

on:
  pull_request:
    branches: [main, develop]

jobs:
  coverage:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.38.x'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Run tests with coverage
        run: flutter test --coverage
      
      - name: Upload to Codecov
        uses: codecov/codecov-action@v4
        with:
          file: coverage/lcov.info
          fail_ci_if_error: true
          flags: unittests
          name: codecov-eureka-square
      
      - name: Comment coverage on PR
        uses: romeovs/lcov-reporter-action@v0.3.1
        with:
          lcov-file: coverage/lcov.info
          github-token: ${{ secrets.GITHUB_TOKEN }}
          minimum-coverage: 80
```

### Coverage Targets by Module:

```
lib/
├── core/           → 95% minimum
│   ├── network/    → 90%
│   ├── storage/    → 90%
│   ├── auth/       → 95%
│   └── error/      → 100%
│
├── features/       → 85% minimum
│   └── */
│       ├── domain/ → 100% (use cases, entities)
│       ├── data/   → 90% (repositories, datasources)
│       └── presentation/ → 80% (providers, screens)
│
└── shared/         → 90% minimum
    └── widgets/    → 85%
```

---

## 🔄 CONTINUOUS TESTING

### Test Automation Matrix:

| Test Type | Frequency | Environment | Timeout |
|-----------|-----------|-------------|---------|
| Unit | Every commit | CI | 5 min |
| Widget | Every commit | CI | 10 min |
| Integration | PR + nightly | CI | 30 min |
| E2E | Nightly + Release | Device farm | 60 min |
| Performance | Weekly | Device farm | 120 min |
| Security | Weekly | CI + Manual | 60 min |

---

**CONTINUE TO:** `06_OBSERVABILITY_MONITORING.md` for crash reporting and analytics setup.
