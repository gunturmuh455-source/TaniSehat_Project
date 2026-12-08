import 'package:flutter_test/flutter_test.dart';

import 'package:tanisehat/main.dart';

void main() {
  testWidgets('TaniSehat smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TaniSehatApp());

    // Verify that our home screen elements are present.
    expect(find.text('Halo, Pak Tani 👋'), findsOneWidget);
    expect(find.text('Layanan Utama'), findsOneWidget);
  });
}
