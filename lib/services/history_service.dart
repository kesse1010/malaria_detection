import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryItem {
  final String label;
  final double confidence;
  final String dateTime;
  final String? imagePath;
  final int? inferenceTime; // ms (model only)
  final int? preprocessTime; // ms
  final String? deviceDetails; // Model + Android Version

  HistoryItem({
    required this.label,
    required this.confidence,
    required this.dateTime,
    this.imagePath,
    this.inferenceTime,
    this.preprocessTime,
    this.deviceDetails,
  });

  Map<String, dynamic> toJson() => {
    'label': label,
    'confidence': confidence,
    'dateTime': dateTime,
    'imagePath': imagePath,
    'inferenceTime': inferenceTime,
    'preprocessTime': preprocessTime,
    'deviceDetails': deviceDetails,
  };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
    label: json['label'],
    confidence: json['confidence']?.toDouble() ?? 0.0,
    dateTime: json['dateTime'],
    imagePath: json['imagePath'],
    inferenceTime: json['inferenceTime'],
    preprocessTime: json['preprocessTime'],
    deviceDetails: json['deviceDetails'],
  );
}

class HistoryService {
  static const String _key = 'scan_history';

  Future<void> saveResult(HistoryItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_key) ?? [];
    history.insert(0, jsonEncode(item.toJson()));
    await prefs.setStringList(_key, history);
  }

  Future<List<HistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_key) ?? [];
    return history.map((item) => HistoryItem.fromJson(jsonDecode(item))).toList();
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
