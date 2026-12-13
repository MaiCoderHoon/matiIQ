import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bhoomiiq/core/theme/tokens.dart';
import 'package:bhoomiiq/shared/widgets/app_icon.dart';

/// Every colour the icon files may use: the brand and art tokens.
final _allowed = <Color>[
  AppColors.primary,
  AppColors.secondary,
  AppColors.accent,
  AppColors.surface,
  AppColors.primaryDark,
  AppColors.sage,
  AppArtColors.grain,
  AppArtColors.stalk,
  AppArtColors.hillNear,
  AppArtColors.trunk,
  AppArtColors.wall,
];

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}'
        .toUpperCase();

void main() {
  group('icon files', () {
    for (final icon in AppIcons.values) {
      test('${icon.name} exists and uses only token colours', () {
        final file = File(icon.assetName);
        expect(file.existsSync(), isTrue);
        final fills = RegExp(
          r'fill="(#[0-9A-Fa-f]{6})"',
        ).allMatches(file.readAsStringSync()).map((m) => m.group(1)!);
        expect(fills, isNotEmpty);
        final allowed = _allowed.map(_hex).toSet();
        for (final fill in fills) {
          expect(allowed, contains(fill.toUpperCase()));
        }
      });
    }

    test('every file in assets/icons is listed in AppIcons', () {
      final files = Directory('assets/icons')
          .listSync()
          .map((f) => f.path.replaceAll('\\', '/'))
          .toSet();
      expect(files, AppIcons.values.map((i) => i.assetName).toSet());
    });
  });

  group('AppIcon', () {
    Future<SvgPicture> pumpIcon(
      WidgetTester tester,
      Widget icon, {
      Color? themeColor,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: IconTheme(
            data: IconThemeData(color: themeColor, size: 40),
            child: icon,
          ),
        ),
      );
      return tester.widget<SvgPicture>(find.byType(SvgPicture));
    }

    testWidgets('takes its size from the icon theme', (tester) async {
      final svg = await pumpIcon(tester, const AppIcon(AppIcons.home));
      expect(svg.width, 40);
      expect(svg.height, 40);
    });

    testWidgets('a single-shape icon follows the theme colour', (tester) async {
      final svg = await pumpIcon(
        tester,
        const AppIcon(AppIcons.home),
        themeColor: AppColors.onPrimary,
      );
      expect(
        svg.colorFilter,
        const ColorFilter.mode(AppColors.onPrimary, BlendMode.srcIn),
      );
    });

    testWidgets('a multi-colour icon keeps its own colours', (tester) async {
      final svg = await pumpIcon(
        tester,
        const AppIcon(AppIcons.sellSmart),
        themeColor: AppColors.onPrimary,
      );
      expect(svg.colorFilter, isNull);
    });

    testWidgets('tint forces one colour on a multi-colour icon', (
      tester,
    ) async {
      final svg = await pumpIcon(
        tester,
        const AppIcon(AppIcons.sellSmart, tint: AppColors.onPrimary),
      );
      expect(
        svg.colorFilter,
        const ColorFilter.mode(AppColors.onPrimary, BlendMode.srcIn),
      );
    });

    testWidgets('a colour for a multi-colour icon is a mistake', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppIcon(AppIcons.sellSmart, color: AppColors.alert),
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('adds nothing for a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpIcon(tester, const AppIcon(AppIcons.alerts));
      expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
      handle.dispose();
    });
  });
}
