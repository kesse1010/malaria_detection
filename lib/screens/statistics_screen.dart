import 'dart:io';
import 'package:flutter/material.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../services/history_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final HistoryService _historyService = HistoryService();
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  int _totalScans = 0;
  double _avgInference = 0.0;
  double _avgPreprocess = 0.0;
  String _deviceName = "Detecting...";
  String _androidVersion = "Detecting...";
  String _memoryUsage = "Measuring...";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _getDeviceInfo(),
      _loadStats(),
    ]);
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getDeviceInfo() async {
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfo.androidInfo;
        _deviceName = "${androidInfo.manufacturer} ${androidInfo.model}";
        _androidVersion = "Android ${androidInfo.version.release} (API ${androidInfo.version.sdkInt})";
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfo.iosInfo;
        _deviceName = iosInfo.name;
        _androidVersion = iosInfo.systemVersion;
      }
    } catch (e) {
      _deviceName = "Unknown";
      _androidVersion = "Unknown";
    }
    
    final heapSize = ProcessInfo.currentRss / (1024 * 1024);
    _memoryUsage = "${heapSize.toStringAsFixed(1)} MB";
  }

  Future<void> _loadStats() async {
    final history = await _historyService.getHistory();
    if (history.isNotEmpty) {
      double totalInf = 0;
      double totalPrep = 0;
      int count = 0;
      
      for (var item in history) {
        if (item.inferenceTime != null) {
          totalInf += item.inferenceTime!;
          totalPrep += (item.preprocessTime ?? 0);
          count++;
        }
      }

      setState(() {
        _totalScans = history.length;
        _avgInference = count > 0 ? totalInf / count : 0.0;
        _avgPreprocess = count > 0 ? totalPrep / count : 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000B21),
      appBar: AppBar(
        title: const Text('System Performance', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('Device Environment'),
                _buildMetricTile('Device Name', _deviceName, Icons.phone_android),
                _buildMetricTile('OS Version', _androidVersion, Icons.info_outline),
                _buildMetricTile('Memory Usage', _memoryUsage, Icons.memory),
                _buildMetricTile('Compute Type', 'CPU (TFLite Default)', Icons.settings_input_component),

                const SizedBox(height: 32),
                _buildSectionHeader('Inference Metrics'),
                _buildMetricTile('Number of Runs', '$_totalScans', Icons.loop),
                _buildMetricTile('Average Latency', '${_avgInference.toStringAsFixed(1)} ms', Icons.speed),
                _buildMetricTile('Preprocessing Time', '${_avgPreprocess.toStringAsFixed(1)} ms', Icons.Timer_outlined),
                
                const SizedBox(height: 32),
                _buildSectionHeader('Benchmark configuration'),
                _buildMetricTile('Reported Value', 'Mean (Average)', Icons.functions),
                _buildMetricTile('Preproc. Included', 'No (Measured Separately)', Icons.Check_box_outline_blank),
                _buildMetricTile('Model Load Included', 'No (Warm-up handled)', Icons.Check_box_outline_blank),

                const SizedBox(height: 40),
                const Center(
                  child: Text(
                    'Performance varies based on device thermal state and background processes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white24, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(color: Colors.cyanAccent, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1931),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.white38),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}
