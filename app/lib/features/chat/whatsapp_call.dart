import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';

/// The business WhatsApp number, from `--dart-define=WHATSAPP_NUMBER=...`, in
/// international form: country code and number, such as 919876543210.
const whatsAppNumber = String.fromEnvironment('WHATSAPP_NUMBER');

/// Where the "Call on WhatsApp" button points.
class WhatsAppCallConfig {
  const WhatsAppCallConfig({this.number = whatsAppNumber});

  /// As given. Only its digits are used.
  final String number;

  /// The number a wa.me link takes: digits only, no plus or spaces. Empty when
  /// no number is set.
  String get digits => number.replaceAll(RegExp(r'[^0-9]'), '');

  bool get hasNumber => digits.isNotEmpty;

  Uri get link => Uri.https('wa.me', '/$digits');
}

final whatsAppCallConfigProvider = Provider<WhatsAppCallConfig>(
  (ref) => const WhatsAppCallConfig(),
);

/// Whether the server says WhatsApp calling is on: the boolean `whatsapp_calling`
/// in its `/health` answer. False without a server, when it cannot be reached,
/// and when the answer has no such field, so the button stays hidden.
final whatsAppCallingEnabledProvider = FutureProvider<bool>((ref) async {
  final api = ref.watch(apiClientProvider);
  if (api == null) return false;
  try {
    final health = await api.getMap('/health');
    return health['whatsapp_calling'] == true;
  } on Exception catch (error) {
    debugPrint('whatsAppCalling: $error');
    // A server that was asleep may be up in a minute; ask again.
    ref.refreshAfter(retryRefresh);
    return false;
  }
});

/// Whether the button shows: a number is set and the server has calling on.
final showWhatsAppCallProvider = Provider<bool>((ref) {
  if (!ref.watch(whatsAppCallConfigProvider).hasNumber) return false;
  return ref.watch(whatsAppCallingEnabledProvider).valueOrNull ?? false;
});

/// Opens WhatsApp.
abstract interface class WhatsAppLauncher {
  /// Opens the chat with [link]. Never throws: returns false when WhatsApp is
  /// not installed or the launch fails.
  Future<bool> open(Uri link);
}

class UrlWhatsAppLauncher implements WhatsAppLauncher {
  const UrlWhatsAppLauncher();

  @override
  Future<bool> open(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('WhatsAppLauncher: could not open $link: $error');
      return false;
    }
  }
}

final whatsAppLauncherProvider = Provider<WhatsAppLauncher>(
  (ref) => const UrlWhatsAppLauncher(),
);
