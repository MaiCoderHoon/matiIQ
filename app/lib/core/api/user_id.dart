import 'package:flutter/foundation.dart' show debugPrint;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

/// A random id made the first time the app runs and kept on the phone, so the
/// backend can tell which pool members are this farmer. It holds nothing about
/// the farmer. When it cannot be saved it still works until the app closes.
Future<String> loadUserId() async {
  final fresh = const Uuid().v4();
  try {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>('device');
    final saved = box.get('userId');
    if (saved != null) return saved;
    await box.put('userId', fresh);
  } catch (error) {
    debugPrint('loadUserId: could not save the id: $error');
  }
  return fresh;
}
