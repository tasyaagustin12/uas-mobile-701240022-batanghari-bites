import 'package:flutter_test/flutter_test.dart';
import 'package:batanghari_bites/main.dart';

void main() {
  testWidgets('Batanghari Bites smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BatanghariBitesApp());
    expect(find.text('Batanghari Bites'), findsWidgets);
  });
}