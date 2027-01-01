import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/alerts_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/crop_doctor/crop_doctor_screen.dart';
import '../../features/language/language_screen.dart';
import '../../features/live_prices/live_prices_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/schemes/scheme_detail_screen.dart';
import '../../features/schemes/scheme_repository.dart' show SchemeId;
import '../../features/schemes/schemes_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/sign_in/sign_in_screen.dart';
import '../../features/sell_smart/mandi_repository.dart' show Crop;
import '../../features/sell_smart/sell_smart_screen.dart';
import '../../features/soil_advisor/soil_advisor_screen.dart';
import '../../features/village_pool/pool_detail_screen.dart';
import '../../features/village_pool/village_pool_screen.dart';
import '../../features/demo/farmer_story_screen.dart';
import '../../features/welcome/welcome_screen.dart';
import '../../shared/widgets/home_screen.dart';
import '../app_language.dart';

class AppRoutes {
  AppRoutes._();

  static const home = '/';
  static const language = '/language';
  static const chat = '/chat';

  /// The voice chat with [question] already typed into its field, as Crop
  /// Doctor's "Ask by voice" opens it. The question is not sent.
  static String chatWith(String question) =>
      Uri(path: chat, queryParameters: {'q': question}).toString();

  static const sellSmart = '/sell-smart';

  /// Sell Smart opened on [crop], as the voice chat's "See mandi list" does.
  static String sellSmartFor(Crop crop) => '$sellSmart?crop=${crop.name}';
  static const livePrices = '/live-prices';
  static const villagePool = '/village-pool';

  /// Village Pool opened on [crop]: that crop's pools first, and the new-pool
  /// sheet starts on it.
  static String villagePoolFor(Crop crop) => '$villagePool?crop=${crop.name}';

  /// The detail view of the pool [id].
  static String poolDetail(String id) =>
      '$villagePool/${Uri.encodeComponent(id)}';

  static const cropDoctor = '/crop-doctor';
  static const soilAdvisor = '/soil-advisor';
  static const schemes = '/schemes';

  /// The detail view of the scheme [id].
  static String schemeDetail(SchemeId id) => '$schemes/${id.name}';
  static const alerts = '/alerts';
  static const calendar = '/calendar';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const profile = '/profile';
  static const settings = '/settings';

  /// The farmer story: 10 quintals of paddy, from the question to the advice.
  static const demoStory = '/demo-story';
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
        builder: (context, state) =>
            ChatScreen(initialQuestion: state.uri.queryParameters['q']),
      ),
      GoRoute(
        path: AppRoutes.sellSmart,
        builder: (context, state) => SellSmartScreen(
          // An unknown or missing ?crop= opens the default crop.
          initialCrop:
              Crop.tryParse(state.uri.queryParameters['crop']) ?? Crop.paddy,
        ),
      ),
      GoRoute(
        path: AppRoutes.livePrices,
        builder: (context, state) => const LivePricesScreen(),
      ),
      GoRoute(
        path: AppRoutes.villagePool,
        builder: (context, state) => VillagePoolScreen(
          // An unknown or missing ?crop= leaves the list as it is.
          initialCrop: Crop.tryParse(state.uri.queryParameters['crop']),
        ),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                PoolDetailScreen(poolId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.demoStory,
        builder: (context, state) => const FarmerStoryScreen(),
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
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => SchemeDetailScreen(
              // An unknown id opens the not-found message.
              schemeId: switch (state.pathParameters['id']) {
                final id? => SchemeId(id),
                null => null,
              },
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.alerts,
        builder: (context, state) => const AlertsScreen(),
      ),
      GoRoute(
        path: AppRoutes.calendar,
        builder: (context, state) => const CalendarScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
