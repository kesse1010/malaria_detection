import 'package:flutter/material.dart';

class ThemeService extends ChangeNotifier {
  Color _accentColor = Colors.cyanAccent;
  
  Color get accentColor => _accentColor;

  void updateTheme(Color newColor) {
    _accentColor = newColor;
    notifyListeners();
  }

  // Define Preset Modes
  static List<Color> get colorOptions => [
    Colors.cyanAccent,
    Colors.greenAccent,
    Colors.blueAccent,
    Colors.purpleAccent,
    Colors.orangeAccent,
  ];
}
