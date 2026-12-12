import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/shared/widgets/feature_tile.dart';
import 'package:bhoomiiq/shared/widgets/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _labels = [
  'Sell Smart',
  'Village Pool',
  'Crop Doctor',
  'Soil Advisor',
  'Govt Schemes',
];

/// A small phone, so large text has little room.
Future<void> _pump(WidgetTester tester, {required double textScale}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const HomeScreen(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls the lazy list until [finder] is built and on screen.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  // Value: protects=every Home tile fits its label at the text sizes CLAUDE.md requires; fails_when=a tile has a fixed height and the label or icon overflows; why_new=no test pinned Home at large text; seam=none; no_claim=real device fonts (test font)
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('the tiles fit at ${scale}x text', (tester) async {
      await _pump(tester, textScale: scale);

      // An overflow is reported as an exception, so this fails on one. The
      // list is lazy: scroll to the end so every tile is laid out.
      for (final label in _labels) {
        await _reveal(tester, find.widgetWithText(FeatureTile, label));
      }
      expect(tester.takeException(), isNull);
    });
  }

  // Value: protects=the last tile can be scrolled clear of the Ask button; fails_when=the grid cannot scroll past the floating button at large text; why_new=the tiles were a fixed grid; seam=none; no_claim=none beyond protects
  testWidgets('at 2.0x text every tile can be reached and tapped', (
    tester,
  ) async {
    await _pump(tester, textScale: 2.0);

    final button = find.byType(FloatingActionButton);
    for (final label in _labels) {
      final tile = find.widgetWithText(FeatureTile, label);
      await _reveal(tester, tile);

      final rect = tester.getRect(tile);
      expect(
        rect.height,
        greaterThanOrEqualTo(56),
        reason: '$label is a 56 dp touch target',
      );
      expect(
        rect.overlaps(tester.getRect(button)),
        isFalse,
        reason: '$label is not under the Ask button',
      );
    }

    // At the end of the list the last row clears the Ask button for good.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(
      tester
          .getRect(find.widgetWithText(FeatureTile, _labels.last))
          .overlaps(tester.getRect(button)),
      isFalse,
    );
  });

  testWidgets('at 2.0x text the labels are not clipped', (tester) async {
    await _pump(tester, textScale: 2.0);

    for (final label in _labels) {
      final tile = find.widgetWithText(FeatureTile, label);
      await _reveal(tester, tile);
      final text = find.text(label);

      expect(
        tester.getRect(tile).contains(tester.getRect(text).topLeft) &&
            tester.getRect(tile).contains(tester.getRect(text).bottomRight),
        isTrue,
        reason: '$label stays inside its tile',
      );
    }
  });
}
