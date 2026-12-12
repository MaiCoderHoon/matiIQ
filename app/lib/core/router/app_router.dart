import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/alerts_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/crop_doctor/crop_doctor_screen.dart';
import '../../features/language/language_screen.dart';
import '../../features/schemes/schemes_screen.dart';
import '../../features/sell_smart/sell_smart_screen.dart';
import '../../features/soil_advisor/soil_advisor_screen.dart';
import '../../features/village_pool/village_pool_screen.dart';
import '../../shared/widgets/home_screen.dart';
import '../app_language.dart';

class AppRoutes {
  AppRoutes._();

  static const home = '/';
  static const language = '/language';
  static const chat = '/chat';
  static const sellSmart = '/sell-smart';
  static const villagePool = '/village-pool';
  static const cropDoctor = '/crop-doctor';
  static const soilAdvisor = '/soil-advisor';
  static const schemes = '/schemes';
  static const alerts = '/alerts';
}

/// The app router. A provider rather than a global so every test and every
/// app instance gets its own location, and so the language redirect can read
/// provider state.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    // Until a language is confirmed, every route leads to the language
    // screen. The screen sets the language before it navigates on, so this
    // is evaluated with the new value and lets the user through.
    redirect: (context, state) {
      final chosen = ref.read(selectedLanguageProvider) != null;
      final atLanguage = state.matchedLocation == AppRoutes.language;
      if (!chosen && !atLanguage) return AppRoutes.language;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellSmart,
        builder: (context, state) => const SellSmartScreen(),
      ),
      GoRoute(
        path: AppRoutes.villagePool,
        builder: (context, state) => const VillagePoolScreen(),
      ),
      GoRoute(
        path: AppRoutes.cropDoctor,
        builder: (context, state) => const CropDoctorScreen(),
      ),
      GoRoute(
        path: AppRoutes.soilAdvisor,
        builder: (context, state) => const SoilAdvisorScreen(),
      ),
      GoRoute(
        path: AppRoutes.schemes,
        builder: (context, state) => const SchemesScreen(),
      ),
      GoRoute(
        path: AppRoutes.alerts,
        builder: (context, state) => const AlertsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
