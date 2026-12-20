import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final accentColor = themeService.accentColor;

    return Scaffold(
      backgroundColor: const Color(0xFF000B21),
      appBar: AppBar(
        title: const Text('About'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withOpacity(0.1),
                  border: Border.all(color: accentColor.withOpacity(0.3), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withOpacity(0.2),
                      blurRadius: 25,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Hero(
                  tag: 'app_logo',
                  child: Image.asset(
                    'assets/icon.png', 
                    height: 80, 
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.medical_services, size: 80, color: accentColor)
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Malaria Detection AI',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              'Version 1.0.0',
              style: TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 32),
            _infoCard(
              'Disease Overview',
              'Malaria is a life-threatening disease caused by parasites transmitted through the bites of infected female Anopheles mosquitoes.',
              Icons.info_outline,
              accentColor,
            ),
            _infoCard(
              'AI-Powered Screening',
              'Utilizes Deep Learning (CNN) to analyze thin blood smear images for Plasmodium parasites within red blood cells.',
              Icons.psychology_outlined,
              accentColor,
            ),
            _infoCard(
              'Preparation Tips',
              '1. Use Giemsa stained smears.\n2. High-quality microscope camera.\n3. Focus on individual cells for best results.',
              Icons.lightbulb_outline,
              accentColor,
            ),
            _infoCard(
              'Contact & Support',
              'For technical issues or feedback, please reach out to us:\n\n📧 Email: support@malariadetect.ai\n🌐 Web: www.malariadetect.ai',
              Icons.contact_support_outlined,
              accentColor,
            ),
            _infoCard(
              'Developers',
              'Developed by the Malaria AI Research Team. Dedicated to leveraging technology for better global health outcomes.',
              Icons.code,
              accentColor,
            ),
            const SizedBox(height: 32),
            const Divider(color: Colors.white10),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                'IMPORTANT: This tool is for screening assistance only. Diagnosis should always be confirmed by a clinical expert.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white30, fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String title, String content, IconData icon, Color accent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1931),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent, brightness: Brightness.dark),
        child: ExpansionTile(
          leading: Icon(icon, color: accent),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                content,
                style: const TextStyle(color: Colors.white70, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
