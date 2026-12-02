
import 'package:flutter_test/flutter_test.dart';
import 'package:little_explorer_ar/main.dart';

void main() {
  testWidgets('Little Explorer home screen loads',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Hello, Little Explorer! 👋'),
        findsOneWidget);

    expect(find.text('Alphabet'), findsOneWidget);
    expect(find.text('Animals'), findsOneWidget);
    expect(find.text('Numbers'), findsOneWidget);
    expect(find.text('Human Body'), findsOneWidget);
    expect(find.text('Solar System'), findsOneWidget);
    expect(find.text('Science'), findsOneWidget);
  });
}
