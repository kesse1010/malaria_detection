import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final accentColor = themeService.accentColor;

    return Scaffold(
      backgroundColor: const Color(0xFF000B21),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu, color: accentColor),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/icon.png', height: 60),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MalariaScan',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        'Rapid Parasite Detection',
                        style: TextStyle(fontSize: 14, color: accentColor, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 40),
              const Text(
                'Welcome to MalariaScan',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                'Analyze blood smears and get AI-powered\nscreening assistance in seconds.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.white70, height: 1.4),
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  Expanded(
                    child: _buildFeatureCard(accentColor, 'Upload & Scan', 'Capture or upload blood smear images from your device.', Icons.biotech_outlined),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildFeatureCard(accentColor, 'AI Analysis', 'Our advanced algorithms screen images for potential malaria parasites.', Icons.psychology_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/scan'),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Start New Scan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/history'),
                  icon: const Icon(Icons.description_outlined, color: Colors.white),
                  label: const Text('View Recent Results', style: TextStyle(fontSize: 18, color: Colors.white)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Disclaimer: This app provides screening support and is not a substitute for professional medical diagnosis.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.white30),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(Color color, String title, String description, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0xFF0A1931),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.white54)),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final accentColor = themeService.accentColor;

    return Drawer(
      backgroundColor: const Color(0xFF000B21),
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF0A1931)),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/icon.png', height: 60),
                  const SizedBox(height: 12),
                  const Text('MALARIA DETECTION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ),
          _buildDrawerItem(accentColor, Icons.history, 'Scan History', () => Navigator.pushNamed(context, '/history')),
          _buildDrawerItem(accentColor, Icons.bar_chart, 'Statistics', () => Navigator.pushNamed(context, '/statistics')),
          _buildDrawerItem(accentColor, Icons.info_outline, 'About Malaria', () => Navigator.pushNamed(context, '/about')),
          const Divider(color: Colors.white10),
          const Padding(
            padding: EdgeInsets.only(left: 16.0, top: 16, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('APP COLOR MODES', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Wrap(
              spacing: 12,
              children: ThemeService.colorOptions.map((color) {
                return GestureDetector(
                  onTap: () => themeService.updateTheme(color),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: accentColor == color ? Colors.white : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('Version 1.0.0', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(Color color, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }
}
