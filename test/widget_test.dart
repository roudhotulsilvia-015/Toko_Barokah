import 'package:flutter_test/flutter_test.dart';

import 'package:toko_barokah/main.dart';

void main() {
  testWidgets('Aplikasi Toko Barokah dapat dimuat', (WidgetTester tester) async {
    await tester.pumpWidget(const TokoBarokahApp());
    expect(find.text('TOKO BAROKAH'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
  });
}
