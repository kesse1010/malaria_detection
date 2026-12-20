import 'dart:io';
import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class TFLiteService {
  Interpreter? _interpreter;
  int _lastInferenceTime = 0; 
  int _lastPreprocessTime = 0;

  int get lastInferenceTime => _lastInferenceTime;
  int get lastPreprocessTime => _lastPreprocessTime;

  Future<void> loadModel() async {
    try {
      // By default, tflite_flutter uses CPU if no delegates are provided.
      _interpreter = await Interpreter.fromAsset('assets/Model/malaria.tflite');
      print('Model loaded successfully (CPU)');
    } catch (e) {
      print('Error loading model: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> runModelOnImage(File imageFile) async {
    try {
      if (_interpreter == null) {
        await loadModel();
      }

      final prepStopwatch = Stopwatch()..start();

      // 1. Read and Decode Image
      final imageData = await imageFile.readAsBytes();
      img.Image? decodedImage = img.decodeImage(imageData);
      if (decodedImage == null) return null;

      // 2. Fix Orientation and Resize
      img.Image originalImage = img.bakeOrientation(decodedImage);
      img.Image resizedImage = img.copyResize(originalImage, width: 224, height: 224);

      // 3. Pre-process: 0-1 Normalization
      var input = Float32List(1 * 224 * 224 * 3);
      int pixelIndex = 0;

      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resizedImage.getPixel(x, y);
          input[pixelIndex++] = pixel.r / 255.0;
          input[pixelIndex++] = pixel.g / 255.0;
          input[pixelIndex++] = pixel.b / 255.0;
        }
      }
      
      prepStopwatch.stop();
      _lastPreprocessTime = prepStopwatch.elapsedMilliseconds;

      // 4. Run inference (Raw Model execution)
      var output = Float32List(1 * 3).reshape([1, 3]);
      final infStopwatch = Stopwatch()..start();
      _interpreter!.run(input.reshape([1, 224, 224, 3]), output);
      infStopwatch.stop();
      _lastInferenceTime = infStopwatch.elapsedMilliseconds;

      // 5. Post-process
      List<double> probabilities = List<double>.from(output[0]);
      int maxIdx = probabilities.indexOf(probabilities.reduce((a, b) => a > b ? a : b));
      final labels = ['Other', 'Parasite', 'Uninfected'];
      
      return {
        'label': labels[maxIdx],
        'confidence': probabilities[maxIdx],
        'inferenceTime': _lastInferenceTime,
        'preprocessTime': _lastPreprocessTime,
        'isGPU': false, // Currently CPU only
      };
    } catch (e) {
      print('Error during analysis: $e');
      return null;
    }
  }

  void dispose() {
    _interpreter?.close();
  }
}
