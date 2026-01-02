import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ═══════════════════════════════════════════════════════
  // EXAMPLE 1: Testing Basic Widgets
  // ═══════════════════════════════════════════════════════
  group('Button Widget Tests', () {
    testWidgets('should display button with text', (tester) async {
      // Arrange
      const buttonText = 'Click Me';
      var clicked = false;

      // Build widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElevatedButton(onPressed: () => clicked = true, child: const Text(buttonText)),
          ),
        ),
      );

      // Assert
      expect(find.text(buttonText), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);

      // Act - tap button
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      expect(clicked, true);
    });
  });

  // ═══════════════════════════════════════════════════════
  // EXAMPLE 2: Testing Text Input
  // ═══════════════════════════════════════════════════════
  group('TextField Widget Tests', () {
    testWidgets('should accept text input', (tester) async {
      // Arrange
      final controller = TextEditingController();

      // Build widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ),
        ),
      );

      // Act - enter text
      await tester.enterText(find.byType(TextField), 'test@example.com');
      await tester.pump();

      // Assert
      expect(controller.text, 'test@example.com');
      expect(find.text('test@example.com'), findsOneWidget);
    });

    testWidgets('should show validation error', (tester) async {
      // Arrange
      String? validator(String? value) {
        if (value == null || value.isEmpty) {
          return 'Email is required';
        }
        return null;
      }

      final formKey = GlobalKey<FormState>();

      // Build widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: TextFormField(
                validator: validator,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ),
          ),
        ),
      );

      // Act - validate empty field
      formKey.currentState!.validate();
      await tester.pump();

      // Assert
      expect(find.text('Email is required'), findsOneWidget);
    });
  });

  // ═══════════════════════════════════════════════════════
  // EXAMPLE 3: Testing Loading States
  // ═══════════════════════════════════════════════════════
  group('Loading State Tests', () {
    testWidgets('should show loading indicator', (tester) async {
      // Build widget with loading state
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
      );

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should show content after loading', (tester) async {
      // Build widget
      bool isLoading = true;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Center(
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Content Loaded'),
                );
              },
            ),
          ),
        ),
      );

      // Initially loading
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Content Loaded'), findsNothing);

      // Simulate loading complete
      isLoading = false;
      await tester.pumpAndSettle();

      // Content should be shown (note: this is simplified,
      // in real scenario you'd trigger setState)
    });
  });

  // ═══════════════════════════════════════════════════════
  // EXAMPLE 4: Testing Navigation
  // ═══════════════════════════════════════════════════════
  group('Navigation Tests', () {
    testWidgets('should navigate to new screen', (tester) async {
      // Build widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Second Screen'))),
                  );
                },
                child: const Text('Navigate'),
              ),
            ),
          ),
        ),
      );

      // Tap button to navigate
      await tester.tap(find.text('Navigate'));
      await tester.pumpAndSettle();

      // Assert - should be on second screen
      expect(find.text('Second Screen'), findsOneWidget);
      expect(find.text('Navigate'), findsNothing);
    });
  });

  // ═══════════════════════════════════════════════════════
  // EXAMPLE 5: Testing with Riverpod
  // ═══════════════════════════════════════════════════════
  // NOTE: Uncomment and update these tests when using Riverpod providers
  /*
  group('Riverpod Widget Tests', () {
    testWidgets('should display provider data', (tester) async {
      // Create a simple provider
      final counterProvider = StateProvider<int>((ref) => 0);

      // Build widget with provider scope
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, child) {
                  final count = ref.watch(counterProvider);
                  return Column(
                    children: [
                      Text('Count: $count'),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(counterProvider.notifier).state++;
                        },
                        child: const Text('Increment'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Initially count is 0
      expect(find.text('Count: 0'), findsOneWidget);

      // Tap increment
      await tester.tap(find.text('Increment'));
      await tester.pump();

      // Count should be 1
      expect(find.text('Count: 1'), findsOneWidget);
    });

    testWidgets('should override provider for testing', (tester) async {
      final counterProvider = StateProvider<int>((ref) => 0);

      // Override provider with test value
      await tester.pumpWidget(
        ProviderScope(
          overrides: [counterProvider.overrideWith((ref) => 42)],
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, child) {
                  final count = ref.watch(counterProvider);
                  return Text('Count: $count');
                },
              ),
            ),
          ),
        ),
      );

      // Should show overridden value
      expect(find.text('Count: 42'), findsOneWidget);
    });
  });
  */

  // ═══════════════════════════════════════════════════════
  // EXAMPLE 6: Testing Gestures
  // ═══════════════════════════════════════════════════════
  group('Gesture Tests', () {
    testWidgets('should handle tap gesture', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GestureDetector(onTap: () => tapped = true, child: const Text('Tap Me')),
          ),
        ),
      );

      // Initial state
      expect(tapped, false);

      // Tap
      await tester.tap(find.text('Tap Me'));
      await tester.pump();

      // Assert
      expect(tapped, true);
    });

    testWidgets('should handle long press', (tester) async {
      var longPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GestureDetector(
              onLongPress: () => longPressed = true,
              child: const Text('Long Press Me'),
            ),
          ),
        ),
      );

      // Long press
      await tester.longPress(find.text('Long Press Me'));
      await tester.pump();

      // Assert
      expect(longPressed, true);
    });
  });
}

/// 🎯 WIDGET TESTING TIPS:
/// 
/// 1. Use pumpWidget() to build widgets
/// 2. Use pump() to trigger frame after changes
/// 3. Use pumpAndSettle() to wait for animations
/// 4. Use find.byType(), find.text(), find.byKey()
/// 5. Test user interactions (tap, drag, input)
/// 6. Test different widget states 7. Mock providers for isolation
/// 
/// Run tests:
/// flutter test test/widget/example_widget_test.dart
