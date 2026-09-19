import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/app.dart';

void main() {
  testWidgets('App smoke test loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SonaraApp(),
      ),
    );

    // Initial state redirect to login or contacts
    expect(find.byType(SonaraApp), findsOneWidget);
  });
}
