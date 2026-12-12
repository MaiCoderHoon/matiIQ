import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screen.dart';

/// From the welcome pages to Home: skips the welcome pages, goes on as a
/// guest and skips the profile.
Future<void> skipFirstRun(WidgetTester tester) async {
  for (final key in ['welcome-skip', 'sign-in-guest', 'profile-skip']) {
    await tapVisible(tester, find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }
}
