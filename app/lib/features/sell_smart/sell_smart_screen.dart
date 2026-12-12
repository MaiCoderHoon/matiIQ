import 'package:flutter/material.dart';

class SellSmartScreen extends StatelessWidget {
  const SellSmartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sell Smart')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Sell Smart is coming soon.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
