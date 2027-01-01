import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_language.dart';
import 'profile.dart';

/// The state the app falls back to for a farmer who has not picked one.
const homeState = 'Odisha';

/// Where the farmer is, from the profile. Empty words mean not given.
typedef FarmerPlace = ({String state, String district});

final farmerPlaceProvider = Provider<FarmerPlace>((ref) {
  final profile = ref.watch(farmerProfileProvider);
  return (
    state: profile?.state.trim() ?? '',
    district: profile?.district.trim() ?? '',
  );
});

extension FarmerPlaceWords on FarmerPlace {
  /// What the backend is asked with. Nothing given means its own default.
  Map<String, String> get query => {
    if (district.isNotEmpty) 'district': district,
    if (state.isNotEmpty) 'state': state,
  };

  /// The state to show prices and schemes for.
  String get stateOrHome => state.isEmpty ? homeState : state;

  /// In Bargarh, or nothing given, which counts as Bargarh everywhere.
  bool get isBargarh =>
      stateOrHome == homeState &&
      (district.isEmpty
          ? state.isEmpty
          : const {'bargarh', 'बरगढ़'}.contains(district.toLowerCase()));
}

typedef Point = ({double latitude, double longitude});

/// Every state and union territory with its districts, and a point in each
/// district for the weather. The backend has the same list.
class IndiaPlaces {
  IndiaPlaces(this._states);

  factory IndiaPlaces.fromJson(Map<String, dynamic> json) => IndiaPlaces({
    for (final MapEntry(:key, :value) in json.entries)
      key: {
        for (final district in (value as Map<String, dynamic>).entries)
          district.key: (
            latitude: ((district.value as List)[0] as num).toDouble(),
            longitude: ((district.value as List)[1] as num).toDouble(),
          ),
      },
  });

  final Map<String, Map<String, Point>> _states;

  List<String> get states => _states.keys.toList();

  List<String> districtsOf(String state) => _states[state]?.keys.toList() ?? [];

  /// Null for a place not on the list.
  Point? pointOf(FarmerPlace place) {
    for (final MapEntry(:key, :value)
        in _states[place.stateOrHome]?.entries ??
            const <MapEntry<String, Point>>[]) {
      if (key.toLowerCase() == place.district.toLowerCase()) return value;
    }
    return null;
  }
}

final indiaPlacesProvider = FutureProvider<IndiaPlaces>(
  (ref) async => IndiaPlaces.fromJson(
    jsonDecode(await rootBundle.loadString('assets/data/districts.json'))
        as Map<String, dynamic>,
  ),
);

/// [state] in the language of the app. English when there is no word for it.
String stateNameIn(String state, AppLanguage language) {
  final names = _stateNames[state];
  final at = const [
    AppLanguage.hindi,
    AppLanguage.odia,
    AppLanguage.bengali,
    AppLanguage.telugu,
    AppLanguage.marathi,
  ].indexOf(language);
  return names == null || at < 0 ? state : names[at];
}

/// Every state and union territory, in English.
List<String> get indiaStates => _stateNames.keys.toList();

/// Hindi, Odia, Bengali, Telugu, Marathi.
const _stateNames = {
  'Andaman and Nicobar Islands': [
    'अंडमान और निकोबार',
    'ଆଣ୍ଡାମାନ ଓ ନିକୋବର',
    'আন্দামান ও নিকোবর',
    'అండమాన్ నికోబార్',
    'अंदमान आणि निकोबार',
  ],
  'Andhra Pradesh': [
    'आंध्र प्रदेश',
    'ଆନ୍ଧ୍ର ପ୍ରଦେଶ',
    'অন্ধ্রপ্রদেশ',
    'ఆంధ్రప్రదేశ్',
    'आंध्र प्रदेश',
  ],
  'Arunachal Pradesh': [
    'अरुणाचल प्रदेश',
    'ଅରୁଣାଚଳ ପ୍ରଦେଶ',
    'অরুণাচল প্রদেশ',
    'అరుణాచల్ ప్రదేశ్',
    'अरुणाचल प्रदेश',
  ],
  'Assam': ['असम', 'ଆସାମ', 'আসাম', 'అస్సాం', 'आसाम'],
  'Bihar': ['बिहार', 'ବିହାର', 'বিহার', 'బీహార్', 'बिहार'],
  'Chandigarh': ['चंडीगढ़', 'ଚଣ୍ଡୀଗଡ଼', 'চণ্ডীগড়', 'చండీగఢ్', 'चंदीगड'],
  'Chhattisgarh': [
    'छत्तीसगढ़',
    'ଛତିଶଗଡ଼',
    'ছত্তিশগড়',
    'ఛత్తీస్‌గఢ్',
    'छत्तीसगड',
  ],
  'Dadra and Nagar Haveli and Daman and Diu': [
    'दादरा और नगर हवेली और दमन और दीव',
    'ଦାଦ୍ରା ଓ ନଗର ହାଭେଳୀ ଏବଂ ଦାମନ ଓ ଦିଉ',
    'দাদরা ও নগর হাভেলি এবং দমন ও দিউ',
    'దాద్రా నగర్ హవేలీ, డామన్ డయ్యూ',
    'दादरा आणि नगर हवेली आणि दमण आणि दीव',
  ],
  'Delhi': ['दिल्ली', 'ଦିଲ୍ଲୀ', 'দিল্লি', 'ఢిల్లీ', 'दिल्ली'],
  'Goa': ['गोवा', 'ଗୋଆ', 'গোয়া', 'గోవా', 'गोवा'],
  'Gujarat': ['गुजरात', 'ଗୁଜରାଟ', 'গুজরাট', 'గుజరాత్', 'गुजरात'],
  'Haryana': ['हरियाणा', 'ହରିୟାଣା', 'হরিয়ানা', 'హర్యానా', 'हरियाणा'],
  'Himachal Pradesh': [
    'हिमाचल प्रदेश',
    'ହିମାଚଳ ପ୍ରଦେଶ',
    'হিমাচল প্রদেশ',
    'హిమాచల్ ప్రదేశ్',
    'हिमाचल प्रदेश',
  ],
  'Jammu and Kashmir': [
    'जम्मू और कश्मीर',
    'ଜାମ୍ମୁ ଓ କାଶ୍ମୀର',
    'জম্মু ও কাশ্মীর',
    'జమ్మూ కాశ్మీర్',
    'जम्मू आणि काश्मीर',
  ],
  'Jharkhand': ['झारखंड', 'ଝାଡ଼ଖଣ୍ଡ', 'ঝাড়খণ্ড', 'జార్ఖండ్', 'झारखंड'],
  'Karnataka': ['कर्नाटक', 'କର୍ଣ୍ଣାଟକ', 'কর্ণাটক', 'కర్ణాటక', 'कर्नाटक'],
  'Kerala': ['केरल', 'କେରଳ', 'কেরল', 'కేరళ', 'केरळ'],
  'Ladakh': ['लद्दाख', 'ଲଦାଖ', 'লাদাখ', 'లడఖ్', 'लडाख'],
  'Lakshadweep': [
    'लक्षद्वीप',
    'ଲାକ୍ଷାଦ୍ୱୀପ',
    'লাক্ষাদ্বীপ',
    'లక్షద్వీప్',
    'लक्षद्वीप',
  ],
  'Madhya Pradesh': [
    'मध्य प्रदेश',
    'ମଧ୍ୟ ପ୍ରଦେଶ',
    'মধ্যপ্রদেশ',
    'మధ్యప్రదేశ్',
    'मध्य प्रदेश',
  ],
  'Maharashtra': [
    'महाराष्ट्र',
    'ମହାରାଷ୍ଟ୍ର',
    'মহারাষ্ট্র',
    'మహారాష్ట్ర',
    'महाराष्ट्र',
  ],
  'Manipur': ['मणिपुर', 'ମଣିପୁର', 'মণিপুর', 'మణిపూర్', 'मणिपूर'],
  'Meghalaya': ['मेघालय', 'ମେଘାଳୟ', 'মেঘালয়', 'మేఘాలయ', 'मेघालय'],
  'Mizoram': ['मिज़ोरम', 'ମିଜୋରାମ', 'মিজোরাম', 'మిజోరం', 'मिझोराम'],
  'Nagaland': ['नागालैंड', 'ନାଗାଲାଣ୍ଡ', 'নাগাল্যান্ড', 'నాగాలాండ్', 'नागालँड'],
  'Odisha': ['ओडिशा', 'ଓଡ଼ିଶା', 'ওড়িশা', 'ఒడిశా', 'ओडिशा'],
  'Puducherry': [
    'पुडुचेरी',
    'ପୁଡୁଚେରୀ',
    'পুদুচেরি',
    'పుదుచ్చేరి',
    'पुदुच्चेरी',
  ],
  'Punjab': ['पंजाब', 'ପଞ୍ଜାବ', 'পাঞ্জাব', 'పంజాబ్', 'पंजाब'],
  'Rajasthan': ['राजस्थान', 'ରାଜସ୍ଥାନ', 'রাজস্থান', 'రాజస్థాన్', 'राजस्थान'],
  'Sikkim': ['सिक्किम', 'ସିକିମ', 'সিকিম', 'సిక్కిం', 'सिक्कीम'],
  'Tamil Nadu': [
    'तमिलनाडु',
    'ତାମିଲନାଡୁ',
    'তামিলনাড়ু',
    'తమిళనాడు',
    'तामिळनाडू',
  ],
  'Telangana': ['तेलंगाना', 'ତେଲେଙ୍ଗାନା', 'তেলেঙ্গানা', 'తెలంగాణ', 'तेलंगणा'],
  'Tripura': ['त्रिपुरा', 'ତ୍ରିପୁରା', 'ত্রিপুরা', 'త్రిపుర', 'त्रिपुरा'],
  'Uttar Pradesh': [
    'उत्तर प्रदेश',
    'ଉତ୍ତର ପ୍ରଦେଶ',
    'উত্তরপ্রদেশ',
    'ఉత్తరప్రదేశ్',
    'उत्तर प्रदेश',
  ],
  'Uttarakhand': [
    'उत्तराखंड',
    'ଉତ୍ତରାଖଣ୍ଡ',
    'উত্তরাখণ্ড',
    'ఉత్తరాఖండ్',
    'उत्तराखंड',
  ],
  'West Bengal': [
    'पश्चिम बंगाल',
    'ପଶ୍ଚିମବଙ୍ଗ',
    'পশ্চিমবঙ্গ',
    'పశ్చిమ బెంగాల్',
    'पश्चिम बंगाल',
  ],
};
