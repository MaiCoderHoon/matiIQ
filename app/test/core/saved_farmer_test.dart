import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/saved_farmer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app opened over [store], as after a restart.
ProviderContainer _open(KeyValueStore store) {
  final container = ProviderContainer(
    overrides: [keyValueStoreProvider.overrideWithValue(store)],
  );
  addTearDown(container.dispose);
  keepFarmer(container);
  return container;
}

void main() {
  test('the first run has no language and no profile', () {
    final app = _open(MemoryKeyValueStore());
    expect(app.read(selectedLanguageProvider), isNull);
    expect(app.read(farmerProfileProvider), isNull);
  });

  test('the language and the profile are there after a restart', () {
    final store = MemoryKeyValueStore();
    final app = _open(store);
    app.read(selectedLanguageProvider.notifier).state = AppLanguage.odia;
    app.read(farmerProfileProvider.notifier).state = const FarmerProfile(
      name: 'Sita',
      village: 'Bheden',
      district: 'Bargarh',
      landAcres: 2.5,
      crops: {'paddy', 'maize'},
    );

    final again = _open(store);
    expect(again.read(selectedLanguageProvider), AppLanguage.odia);
    final profile = again.read(farmerProfileProvider)!;
    expect(
      (profile.name, profile.village, profile.district, profile.landAcres),
      ('Sita', 'Bheden', 'Bargarh', 2.5),
    );
    expect(profile.crops, {'paddy', 'maize'});
  });

  test('damaged data counts as a first run', () async {
    final store = MemoryKeyValueStore();
    await store.write('farmer-language', 'xx');
    await store.write('farmer-profile', '{"name": 3');
    final app = _open(store);
    expect(app.read(selectedLanguageProvider), isNull);
    expect(app.read(farmerProfileProvider), isNull);
  });
}
