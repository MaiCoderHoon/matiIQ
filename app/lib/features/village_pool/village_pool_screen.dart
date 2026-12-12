import 'package:flutter/material.dart';

class VillagePoolScreen extends StatelessWidget {
  const VillagePoolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Village Pool')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Village Pool is coming soon.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
