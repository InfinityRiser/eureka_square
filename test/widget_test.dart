import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eureka_square/app/app.dart';

void main() {
  testWidgets('App renders successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: EurekaSquareApp(),
      ),
    );

    // Wait for splash screen to render
    await tester.pump();

    // Verify the app title is displayed
    expect(find.text('Eureka Square'), findsOneWidget);
  });
}
