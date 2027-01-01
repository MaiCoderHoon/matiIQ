import 'dart:ui' as ui;

import 'package:bhoomiiq/shared/widgets/living_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('every picture is bundled and keeps its shape', (tester) async {
    await tester.runAsync(() async {
      for (final art in Art.values) {
        final bytes = await rootBundle.load(art.asset);
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(),
        );
        final image = (await codec.getNextFrame()).image;
        expect(
          image.height / image.width,
          closeTo(art.ratio, 0.001),
          reason: art.name,
        );
        image.dispose();
        codec.dispose();
      }
    });
  });

  test('talking moves the jaw and leaves the eyes alone', () {
    var jaw = 0.0;
    var eyes = 0.0;
    for (var i = 0; i < 100; i++) {
      jaw = [
        jaw,
        Warps.talk(0.485, 0.55, i / 100).dy.abs(),
      ].reduce((a, b) => a > b ? a : b);
      eyes = [
        eyes,
        Warps.talk(0.45, 0.34, i / 100).distance,
      ].reduce((a, b) => a > b ? a : b);
    }
    expect(jaw, greaterThan(0.008));
    expect(eyes, 0);
  });

  testWidgets('a bending picture draws, and survives being left and reopened', (
    tester,
  ) async {
    const paddy = Center(
      child: LivingArt(Art.paddy, width: 100, warp: Warps.sway),
    );
    for (var visit = 0; visit < 2; visit++) {
      await tester.pumpWidget(paddy);
      await tester.runAsync(
        () => precacheImage(
          Art.paddy.image,
          tester.element(find.byType(LivingArt)),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(LivingArt),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });
}
