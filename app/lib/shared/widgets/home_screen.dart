import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import 'feature_tile.dart';

const double _padding = 16;
const double _gap = 16;

/// Height of the Ask button and the space around it.
const double _askButtonClearance = 72;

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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final tiles = [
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
          ];
          // A tile is square at normal text size. Each row is as tall as its
          // tallest tile, so larger text makes the row taller instead of
          // overflowing a fixed cell.
          final side = (constraints.maxWidth - _padding * 2 - _gap) / 2;
          return ListView(
            // Room under the last row for the Ask button, so it can be
            // scrolled clear of it.
            padding: EdgeInsets.fromLTRB(
              _padding,
              _padding,
              _padding,
              _padding +
                  _askButtonClearance +
                  MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              for (var i = 0; i < tiles.length; i += 2) ...[
                if (i > 0) const SizedBox(height: _gap),
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: side),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: tiles[i]),
                        const SizedBox(width: _gap),
                        Expanded(
                          child: i + 1 < tiles.length
                              ? tiles[i + 1]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.chat),
        icon: const Icon(Icons.mic),
        label: const Text('Ask BhoomiIQ'),
      ),
    );
  }
}
