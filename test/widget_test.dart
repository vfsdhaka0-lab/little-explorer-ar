
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_explorer_ar/main.dart';

void main() {
  testWidgets('Little Explorer home screen loads',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Check the welcome message.
    expect(
      find.text('Hello, Little Explorer! 👋'),
      findsOneWidget,
    );

    // Scroll through the grid to check all six categories.
    final categories = [
      'Alphabet',
      'Animals',
      'Numbers',
      'Human Body',
      'Solar System',
      'Science',
    ];

    for (final category in categories) {
      await tester.scrollUntilVisible(
        find.text(category),
        250,
        scrollable: find.byType(Scrollable).last,
      );

      await tester.pumpAndSettle();

      expect(find.text(category), findsOneWidget);
    }
  });
}
