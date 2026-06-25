import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app_name_tbd/main.dart';

void main() {
  testWidgets('App boots without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: CityApp()),
    );
    // Smoke test only — full screen test once Firebase test mocks are added.
    await tester.pump();
  });
}
