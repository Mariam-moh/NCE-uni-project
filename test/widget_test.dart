import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nce_project/di/injection.dart';
import 'package:nce_project/main.dart';

void main() {
  setUpAll(() {
    WidgetsFlutterBinding.ensureInitialized();
    configureDependencies();
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    // Use a phone-like viewport to avoid splash overflow in tests.
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const NceApp());

    // Advance fake time until splash animations and auth/me settle.
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(NceApp), findsOneWidget);
  });
}
