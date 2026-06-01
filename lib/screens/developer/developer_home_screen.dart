import 'package:flutter/material.dart';

class DeveloperHomeScreen extends StatelessWidget {
  const DeveloperHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer Area'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Master Admin Navigation',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          _buildNavButton(context, 'Agent Screen', '/agent'),
          _buildNavButton(context, 'Chef Groupe Screen', '/chef_groupe'),
          _buildNavButton(context, 'Chef Cite Screen', '/chef_cite'),
          _buildNavButton(context, 'Directeur Screen', '/directeur'),
          _buildNavButton(context, 'Directeur Regional Screen', '/directeur_regional'),
          _buildNavButton(context, 'Comptable Screen', '/comptable'),
        ],
      ),
    );
  }

  Widget _buildNavButton(BuildContext context, String title, String route) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushNamed(context, route);
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.all(16),
        ),
        child: Text(title, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
