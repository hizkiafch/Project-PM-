import 'package:flutter_test/flutter_test.dart';
import 'package:tugasku/main.dart';

void main() {
  testWidgets('TugasKu app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TugasKuApp());
    expect(find.text('TugasKu'), findsOneWidget);
  });
}