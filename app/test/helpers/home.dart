import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Taps a Home control by its [HomeKeys] key. Home is a lazy scrolling page,
/// so a tile below the fold on a small phone is not built yet: scroll until
/// it exists and is on screen, then tap it.
Future<void> tapOnHome(WidgetTester tester, Key key) async {
  final control = find.byKey(key);
  await tester.scrollUntilVisible(
    control,
    200,
    scrollable: find
        .descendant(
          of: find.byType(HomeScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(control);
  await tester.pumpAndSettle();
}
