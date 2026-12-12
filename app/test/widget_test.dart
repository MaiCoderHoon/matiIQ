import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bhoomiiq/main.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';

import 'helpers/first_run.dart';

void main() {
  testWidgets('launch shows the language screen, then Home in Hindi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: BhoomiIqApp()));
    await tester.pumpAndSettle();

    // Launch lands on the language screen first; Continue leads through the
    // first-run screens, each skippable, to Home.
    expect(find.byType(HomeScreen), findsNothing);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await skipFirstRun(tester);

    // Hindi is preselected (design decision 11A), so Home speaks Hindi.
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('BhoomiIQ'), findsOneWidget);
    for (final label in const [
      'सही दाम',
      'गाँव पूल',
      'फ़सल डॉक्टर',
      'मिट्टी सलाह',
      'सरकारी योजनाएँ',
      'सूचनाएँ',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });
}
