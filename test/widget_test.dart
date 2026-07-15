import 'package:flutter_test/flutter_test.dart';
import 'package:guessly_app/main.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const GuesslyApp());
    expect(find.text('GUESSLY'), findsOneWidget);
  });
}
