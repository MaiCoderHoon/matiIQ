import 'package:flutter/material.dart';

class CropDoctorScreen extends StatelessWidget {
  const CropDoctorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crop Doctor')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Crop Doctor is coming soon.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
