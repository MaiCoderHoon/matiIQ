import 'package:go_router/go_router.dart';

import '../../features/alerts/alerts_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/crop_doctor/crop_doctor_screen.dart';
import '../../features/schemes/schemes_screen.dart';
import '../../features/sell_smart/sell_smart_screen.dart';
import '../../features/soil_advisor/soil_advisor_screen.dart';
import '../../features/village_pool/village_pool_screen.dart';
import '../../shared/widgets/home_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const home = '/';
  static const chat = '/chat';
  static const sellSmart = '/sell-smart';
  static const villagePool = '/village-pool';
  static const cropDoctor = '/crop-doctor';
  static const soilAdvisor = '/soil-advisor';
  static const schemes = '/schemes';
  static const alerts = '/alerts';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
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
