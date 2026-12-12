import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Limits [finder] to the screen's scrolling content, so the language button
/// and bell in the app bar are not counted with the screen's own controls.
Finder inBody(Finder finder) =>
    find.descendant(of: find.byType(CustomScrollView), matching: finder);

/// Scrolls [finder] into view, then taps it. Screens open with a title band,
/// so controls further down start below the fold, and a lazy list may not
/// have built them yet.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}
