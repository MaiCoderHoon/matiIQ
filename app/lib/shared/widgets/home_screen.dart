import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import 'feature_tile.dart';

/// App home: entry point for the voice chat assistant plus the five
/// core farmer-facing tools, laid out as tiles.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BhoomiIQ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Alerts',
            onPressed: () => context.push(AppRoutes.alerts),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            FeatureTile(
              icon: Icons.sell_outlined,
              label: 'Sell Smart',
              onTap: () => context.push(AppRoutes.sellSmart),
            ),
            FeatureTile(
              icon: Icons.groups_outlined,
              label: 'Village Pool',
              onTap: () => context.push(AppRoutes.villagePool),
            ),
            FeatureTile(
              icon: Icons.local_hospital_outlined,
              label: 'Crop Doctor',
              onTap: () => context.push(AppRoutes.cropDoctor),
            ),
            FeatureTile(
              icon: Icons.terrain_outlined,
              label: 'Soil Advisor',
              onTap: () => context.push(AppRoutes.soilAdvisor),
            ),
            FeatureTile(
              icon: Icons.policy_outlined,
              label: 'Govt Schemes',
              onTap: () => context.push(AppRoutes.schemes),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.chat),
        icon: const Icon(Icons.mic),
        label: const Text('Ask BhoomiIQ'),
      ),
    );
  }
}
