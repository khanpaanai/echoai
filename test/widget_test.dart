import 'package:flutter_test/flutter_test.dart';
import 'package:aura/main.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(const AuraApp());
    expect(find.text('AURA'), findsOneWidget);
  });
}
