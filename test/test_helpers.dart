library test_helpers;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Test helpers and utilities for the test suite

/// Base mock classes for common dependencies
class MockNavigator extends Mock {}

/// Test data builders for creating test objects
class UserBuilder {
  String id = '123';
  String email = 'test@example.com';
  String? displayName = 'Test User';

  UserBuilder withId(String id) {
    this.id = id;
    return this;
  }

  UserBuilder withEmail(String email) {
    this.email = email;
    return this;
  }

  UserBuilder withDisplayName(String? name) {
    displayName = name;
    return this;
  }

  Map<String, dynamic> buildMap() {
    return {'id': id, 'email': email, 'displayName': displayName};
  }
}

/// Test fixtures - pre-made test data
class TestFixtures {
  static final validEmail = 'test@example.com';
  static final validPassword = 'Password123!';
  static final invalidEmail = 'invalid-email';
  static final weakPassword = '123';

  static Map<String, dynamic> get validUser => {
    'id': '123',
    'email': validEmail,
    'displayName': 'Test User',
  };

  static Map<String, dynamic> get validLoginParams => {
    'email': validEmail,
    'password': validPassword,
  };

  static Map<String, dynamic> get validRegisterParams => {
    'email': validEmail,
    'password': validPassword,
    'displayName': 'Test User',
  };
}

/// Pump and settle wrapper for widget tests
Future<void> pumpApp(WidgetTester tester, Widget widget, {Duration? duration}) async {
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle(duration ?? const Duration(seconds: 1));
}

/// Find widget by key helper
Finder findByKey(String key) => find.byKey(Key(key));

/// Enter text helper
Future<void> enterText(WidgetTester tester, String key, String text) async {
  await tester.enterText(findByKey(key), text);
  await tester.pump();
}

/// Tap button helper
Future<void> tapButton(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}
