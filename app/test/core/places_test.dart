import 'dart:convert';
import 'dart:io';

import 'package:bhoomiiq/core/app_language.dart';
import 'package:bhoomiiq/core/last_known_cache.dart';
import 'package:bhoomiiq/core/places.dart';
import 'package:bhoomiiq/core/profile.dart';
import 'package:bhoomiiq/core/saved_farmer.dart';
import 'package:bhoomiiq/features/schemes/scheme_repository.dart';
import 'package:bhoomiiq/features/schemes/schemes_controller.dart';
import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final places = IndiaPlaces.fromJson(
    jsonDecode(File('assets/data/districts.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('every state has districts and a name in every language', () {
    expect(places.states, hasLength(36));
    for (final state in places.states) {
      expect(places.districtsOf(state), isNotEmpty);
      for (final language in AppLanguage.values) {
        expect(
          stateNameIn(state, language) == state,
          language == AppLanguage.english,
          reason: '$state $language',
        );
      }
    }
  });

  test('districts with one name are told apart by their state', () {
    final bihar = places.pointOf((state: 'Bihar', district: 'Aurangabad'));
    expect(bihar?.latitude, closeTo(24.8, 0.3));
    expect(places.pointOf((state: 'Bihar', district: 'Nowhere')), isNull);
  });

  test('only Bargarh, or nothing given, counts as Bargarh', () {
    expect((state: '', district: '').isBargarh, isTrue);
    expect((state: '', district: 'Bargarh').isBargarh, isTrue);
    expect((state: 'Odisha', district: 'Bargarh').isBargarh, isTrue);
    expect((state: 'Odisha', district: 'Koraput').isBargarh, isFalse);
    expect((state: 'Punjab', district: 'Ludhiana').isBargarh, isFalse);
  });

  test('the state decides the crops and the schemes', () {
    expect(Crop.liveSellCrops('Punjab'), Crop.values);
    expect(Crop.liveSellCrops('Odisha'), isNot(contains(Crop.wheat)));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(homeStateProvider), IndiaState.odisha);
    container.read(farmerProfileProvider.notifier).state = const FarmerProfile(
      name: 'Asha',
      village: '',
      district: 'Ludhiana',
      state: 'Punjab',
      landAcres: null,
      crops: {},
    );
    expect(container.read(homeStateProvider), const IndiaState('Punjab'));
  });

  test('a profile saved before states existed still opens', () async {
    final store = MemoryKeyValueStore();
    await store.write(
      'farmer-profile',
      '{"name":"Sita","village":"","district":"Bargarh","landAcres":null,"crops":[]}',
    );
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    keepFarmer(container);
    expect(container.read(farmerPlaceProvider), (
      state: '',
      district: 'Bargarh',
    ));
  });
}
