import 'package:flutter_test/flutter_test.dart';

import 'package:chipicakes_pos/main.dart';

void main() {
  testWidgets('ChipiCakesApp menampilkan splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ChipiCakesApp());
    await tester.pump();

    expect(find.text('ChipiCakes-POS'), findsOneWidget);
  });
}
