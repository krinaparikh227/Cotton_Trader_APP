// Basic Flutter widget test for CottonTraderApp.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cotton_trader/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: CottonTraderApp(),
      ),
    );

    // Verify that app builds without crashing
    expect(find.byType(CottonTraderApp), findsOneWidget);
  });
}
