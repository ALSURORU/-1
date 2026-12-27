import 'package:flutter_test/flutter_test.dart';
import 'package:museum_in_your_pocket/main.dart';

void main() {
  testWidgets('يعرض التطبيق اسم متحف في جيبك', (tester) async {
    await tester.pumpWidget(const MuseumApp());
    expect(find.text('متحف في جيبك'), findsOneWidget);
    expect(find.text('ابدأ الرحلة'), findsOneWidget);
  });
}
