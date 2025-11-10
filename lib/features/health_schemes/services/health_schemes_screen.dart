// lib/features/health_schemes/screens/health_schemes_screen.dart

// --- FIX: Added all necessary imports ---
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../health_scheme.dart';
import 'health_scheme_service.dart';

class HealthSchemesScreen extends StatefulWidget {
  const HealthSchemesScreen({super.key});

  @override
  State<HealthSchemesScreen> createState() => _HealthSchemesScreenState();
}

class _HealthSchemesScreenState extends State<HealthSchemesScreen> {
  late Future<List<HealthScheme>> _schemesFuture;

  @override
  void initState() {
    super.initState();
    _schemesFuture = HealthSchemeService().fetchSchemes();
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $urlString')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Government Health Schemes'),
      ),
      body: FutureBuilder<List<HealthScheme>>(
        future: _schemesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No health schemes found.'));
          }

          final schemes = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: schemes.length,
            itemBuilder: (context, index) {
              final scheme = schemes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 20.0),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(scheme.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4F6367))),
                      const SizedBox(height: 12),
                      Text(scheme.shortDescription, style: const TextStyle(fontSize: 15, height: 1.4)),
                      const Divider(height: 24),
                      _buildInfoSection('Eligibility', scheme.eligibility),
                      const SizedBox(height: 12),
                      _buildInfoSection('Benefits', scheme.benefits),
                      const SizedBox(height: 20),
                      Center(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Learn More & Apply'),
                          onPressed: () => _launchURL(scheme.officialLink),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(content, style: const TextStyle(fontSize: 15, height: 1.4)),
      ],
    );
  }
}
