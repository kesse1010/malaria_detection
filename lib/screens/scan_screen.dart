import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/tflite_service.dart';
import '../services/history_service.dart';
import '../services/theme_service.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  File? _image;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();
  final TFLiteService _tfliteService = TFLiteService();
  final HistoryService _historyService = HistoryService();

  @override
  void initState() {
    super.initState();
    _tfliteService.loadModel();
  }

  @override
  void dispose() {
    _tfliteService.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? selectedImage = await _picker.pickImage(source: source);
    if (selectedImage != null) {
      setState(() {
        _image = File(selectedImage.path);
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_image == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // Small delay for UI feel
      await Future.delayed(const Duration(milliseconds: 500));
      final results = await _tfliteService.runModelOnImage(_image!);

      if (results != null && results.isNotEmpty) {
        final topResult = results;
        final String label = topResult['label'];
        final double confidence = topResult['confidence'];
        final int inferenceTime = topResult['inferenceTime'] ?? 0;

        await _historyService.saveResult(HistoryItem(
          label: label,
          confidence: confidence,
          dateTime: DateTime.now().toIso8601String(),
          imagePath: _image!.path,
          inferenceTime: inferenceTime, preprocessTime: topResult['preprocessTime'],
        ));

        if (mounted) {
          _showResultDialog(label, confidence, inferenceTime);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Analysis failed.'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  void _showResultDialog(String label, double confidence, int inferenceTime) {
    final themeService = Provider.of<ThemeService>(context, listen: false);
    final accentColor = themeService.accentColor;
    
    bool isParasitized = label.toLowerCase() == 'parasite';
    bool isInvalid = label.toLowerCase() == 'other';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0A1931),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isInvalid 
            ? 'Invalid Image' 
            : (isParasitized ? 'Parasite Detected' : 'Scan Result'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isInvalid ? Colors.orangeAccent : (isParasitized ? Colors.redAccent : accentColor),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: FileImage(_image!),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isInvalid ? 'INVALID IMAGE' : label.toUpperCase(), 
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)
            ),
            if (!isInvalid) ...[
              Text('Confidence: ${(confidence * 100).toStringAsFixed(1)}%', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 4),
              Text('Inference Time: ${inferenceTime}ms', style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
            const SizedBox(height: 16),
            Text(
              isInvalid 
                ? 'The AI could not identify a valid blood smear. Please ensure the image is clear and focused.'
                : 'This result is for screening support. Please consult a professional for medical diagnosis.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white38),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CLOSE', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/history');
            },
            style: ElevatedButton.styleFrom(backgroundColor: accentColor, foregroundColor: Colors.black),
            child: const Text('VIEW HISTORY'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Provider.of<ThemeService>(context).accentColor;

    return Scaffold(
      backgroundColor: const Color(0xFF000B21),
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: const Text('Detection', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 350,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A1931),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white10, width: 2),
                ),
                child: _image != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.file(_image!, fit: BoxFit.contain, width: double.infinity, height: double.infinity),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.image_search_outlined, size: 80, color: Colors.white24),
                          SizedBox(height: 16),
                          Text('No image selected', style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.w500)),
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _buildSourceButton(accentColor, 'Camera', Icons.camera_alt_outlined, () => _pickImage(ImageSource.camera))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildSourceButton(accentColor, 'Gallery', Icons.image_outlined, () => _pickImage(ImageSource.gallery))),
                ],
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A00),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange.withOpacity(0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Colors.orange, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tip: For accurate results, ensure the blood smear image is well-lit and clearly focused.',
                        style: TextStyle(color: Colors.orange.shade200, fontSize: 14, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: (_image == null || _isAnalyzing) ? null : _analyzeImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.white10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isAnalyzing ? const CircularProgressIndicator(color: Colors.black) : const Text('START ANALYSIS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ),
              ),
              const SizedBox(height: 24),
              Text('How to use:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: accentColor)),
              const SizedBox(height: 12),
              _buildStep(accentColor, 1, 'Capture or upload a clear image of a stained blood smear.'),
              _buildStep(accentColor, 2, 'Ensure the image is centered and well-focused.'),
              _buildStep(accentColor, 3, 'Tap "Start Analysis" and wait for the AI result.'),
              _buildStep(accentColor, 4, 'Consult a healthcare professional for clinical confirmation.'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(Color accent, int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 12, backgroundColor: accent, child: Text(number.toString(), style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold))),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.white70))),
        ],
      ),
    );
  }

  Widget _buildSourceButton(Color accent, String label, IconData icon, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: accent),
      label: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: Colors.white24), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    );
  }
}
