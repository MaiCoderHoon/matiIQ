import 'dart:async';

import 'package:bhoomiiq/shared/motion/motion.dart';

/// Endless loops are off in tests, or nothing would ever settle.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Motion.ambient = false;
  await testMain();
}
