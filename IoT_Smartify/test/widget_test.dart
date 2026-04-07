import 'package:flutter_test/flutter_test.dart';
import 'package:lab_smartify/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SmartifyApp());

    // Verify that the Home page placeholder text shows up
    expect(find.text('Home Placeholder'), findsOneWidget);
  });
}
