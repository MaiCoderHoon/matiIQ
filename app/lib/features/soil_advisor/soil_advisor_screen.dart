import 'package:flutter/material.dart';

class SoilAdvisorScreen extends StatelessWidget {
  const SoilAdvisorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Soil Advisor')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Soil Advisor is coming soon.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
