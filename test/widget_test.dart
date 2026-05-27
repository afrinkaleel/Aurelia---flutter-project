import 'package:flutter_test/flutter_test.dart';
import 'package:aurelia/app.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AureliaApp());

    // Verify that Splash Screen appears
    expect(find.text('Splash Screen'), findsWidgets);
  });
}
