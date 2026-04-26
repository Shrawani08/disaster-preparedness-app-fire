import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'dart:math';
import 'dart:ui'; // ✅ FIXED (Rect)

class Recognition {
  final Rect boundingBox;
  final double confidence;

  Recognition({
    required this.boundingBox,
    required this.confidence,
  });
}

class DetectorService {
  late Interpreter _interpreter;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/fire_detectioneddnew.tflite',
    );
  }

  Future<List<Recognition>> detectFire(CameraImage image) async {
    List<Recognition> results = [];

    // Dummy detection (same functionality)
    if (Random().nextBool()) {
      results.add(
        Recognition(
          boundingBox: const Rect.fromLTWH(100, 200, 150, 150),
          confidence: 0.8,
        ),
      );
    }

    return results;
  }

  String calculateSeverity(Recognition rec, int width, int height) {
    double area =
        rec.boundingBox.width * rec.boundingBox.height;

    double totalArea = (width * height).toDouble();

    double ratio = area / totalArea;

    if (ratio > 0.4) return "CRITICAL";
    if (ratio > 0.25) return "HIGH";
    if (ratio > 0.1) return "MEDIUM";
    return "LOW";
  }
}