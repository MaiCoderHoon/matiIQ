import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a message to Android's share sheet, so the farmer can send it on in
/// WhatsApp or by SMS. Tests replace it, because the real sheet needs a phone.
final schemeSharerProvider = Provider<Future<void> Function(String text)>(
  (ref) =>
      (text) => SharePlus.instance.share(ShareParams(text: text)),
);
