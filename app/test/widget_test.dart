import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bhoomiiq/main.dart';

void main() {
  testWidgets('home screen shows the five feature tiles', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: BhoomiIqApp()),
    );
    await tester.pumpAndSettle();

    // Launch lands on the language screen first; Continue leads to home.
    expect(find.text('Sell Smart'), findsNothing);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('BhoomiIQ'), findsOneWidget);
    expect(find.text('Sell Smart'), findsOneWidget);
    expect(find.text('Village Pool'), findsOneWidget);
    expect(find.text('Crop Doctor'), findsOneWidget);
    expect(find.text('Soil Advisor'), findsOneWidget);
    expect(find.text('Govt Schemes'), findsOneWidget);
  });
}
