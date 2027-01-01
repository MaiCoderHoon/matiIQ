import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_language.dart';
import 'last_known_cache.dart';
import 'profile.dart';

const _languageKey = 'farmer-language';
const _profileKey = 'farmer-profile';

/// Puts back the language and the profile the farmer chose last time, and
/// saves every later change on the phone. Without it, closing the app sends
/// the farmer through the first-run screens again.
///
/// Called once, before the first frame. Damaged data counts as none.
void keepFarmer(ProviderContainer container) {
  final store = container.read(keyValueStoreProvider);

  final code = store.read(_languageKey);
  for (final language in AppLanguage.values) {
    if (language.code == code) {
      container.read(selectedLanguageProvider.notifier).state = language;
    }
  }
  container.read(farmerProfileProvider.notifier).state = _profileFromText(
    store.read(_profileKey),
  );

  void save(String key, String value) => store
      .write(key, value)
      .catchError((Object error) => debugPrint('keepFarmer: $key: $error'));

  container.listen(selectedLanguageProvider, (_, language) {
    if (language != null) save(_languageKey, language.code);
  });
  container.listen(farmerProfileProvider, (_, profile) {
    save(_profileKey, profile == null ? '' : _profileToText(profile));
  });
}

String _profileToText(FarmerProfile profile) => jsonEncode({
  'name': profile.name,
  'village': profile.village,
  'villageCode': profile.villageCode,
  'district': profile.district,
  'state': profile.state,
  'landAcres': profile.landAcres,
  'crops': profile.crops.toList(),
});

FarmerProfile? _profileFromText(String? text) {
  if (text == null || text.isEmpty) return null;
  try {
    final json = jsonDecode(text) as Map<String, dynamic>;
    return FarmerProfile(
      name: json['name'] as String,
      village: json['village'] as String,
      villageCode: json['villageCode'] as int?,
      district: json['district'] as String,
      // Missing on a profile saved by an older version.
      state: json['state'] as String? ?? '',
      landAcres: (json['landAcres'] as num?)?.toDouble(),
      crops: (json['crops'] as List<dynamic>).cast<String>().toSet(),
    );
  } catch (error) {
    debugPrint('keepFarmer: the saved profile cannot be read: $error');
    return null;
  }
}
