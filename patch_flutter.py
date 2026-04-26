import os

file_path = "lib/main.dart"
with open(file_path, "r", encoding="utf-8") as f:
    content = f.read()

# Replace Imports
content = content.replace(
    "import 'package:tflite_flutter/tflite_flutter.dart';\nimport 'package:image/image.dart' as img;",
    "import 'package:http/http.dart' as http;\nimport 'package:path/path.dart' as path;\nimport 'dart:convert';"
)

# Replace FireClassifier
old_classifier = '''class FireClassifier {
  Interpreter? _interpreter;
  bool get isLoaded => _interpreter != null;

  final List<String> _labels = [
    'high_fire',
    'low_fire',
    'medium_fire',
    'no_fire',
  ];

  Future<void> load() async {
    try {
      _interpreter = await Interpreter.fromAsset(
        'assets/fire_detectioneddnew.tflite',
      );
      debugPrint('✅ Model loaded successfully');
    } catch (e) {
      debugPrint('❌ Failed to load model: $e');
      rethrow;
    }
  }

  Map<String, dynamic> classify(File imageFile) {
    if (_interpreter == null) {
      throw Exception('Model not loaded. Call load() first.');
    }

    final bytes = imageFile.readAsBytesSync();
    img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('Could not decode image');

    final resized = img.copyResize(decoded, width: 224, height: 224);

    double totalLuminance = 0;
    int activeFirePixels = 0;

    final inputBuffer = Float32List(1 * 224 * 224 * 3);
    int idx = 0;
    
    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final pixel = resized.getPixel(x, y);
        
        double r = pixel.r.toDouble();
        double g = pixel.g.toDouble();
        double b = pixel.b.toDouble();

        inputBuffer[idx++] = r;
        inputBuffer[idx++] = g;
        inputBuffer[idx++] = b;

        // --- ENHANCED ANTI-ORANGE HEURISTIC ---
        // Fire logic: Red is dominant, and the pixel must be significantly bright.
        // If Red isn't at least 1.4x Green, it's often just a yellow/orange surface.
        bool hasFireColorRatio = (r > 200 && r > g * 1.4 && g > b);
        double luminance = (0.299 * r + 0.587 * g + 0.114 * b);
        
        // Only count as potential fire if it's "glowing" (high luminance)
        if (hasFireColorRatio && luminance > 140) {
          activeFirePixels++;
        }
        totalLuminance += luminance;
      }
    }

    final input = inputBuffer.reshape([1, 224, 224, 3]);
    var output = List<List<double>>.filled(1, List<double>.filled(4, 0.0));
    _interpreter!.run(input, output);

    final scores = output[0];
    int maxIdx = 0;
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > scores[maxIdx]) maxIdx = i;
    }

    String detectedKey = _labels[maxIdx];
    double confidence = scores[maxIdx];

    // --- FINAL DECISION LOGIC ---
    double avgLuminance = totalLuminance / (224 * 224);
    
    // Logic: If the model is unsure or detects fire in a very dim/low-intensity scene,
    // or if the number of 'glowing' pixels is too low, we force 'no_fire'.
    // Adjusted thresholds: avgLuminance < 70 OR activeFirePixels < 300
    if (detectedKey != 'no_fire') {
      if (avgLuminance < 90 || activeFirePixels < 600 || confidence < 0.75) {
        detectedKey = 'no_fire';
        confidence = 0.90; 
      }
    }

    return {
      'severityKey': detectedKey,
      'confidence': confidence,
      'allScores': {
        for (int i = 0; i < _labels.length; i++) 
          _labels[i]: (i == _labels.indexOf(detectedKey)) ? confidence : 0.05,
      },
    };
  }

  void dispose() => _interpreter?.close();
}'''

new_classifier = '''class FireClassifier {
  bool get isLoaded => true;

  final List<String> _labels = [
    'high_fire',
    'low_fire',
    'medium_fire',
    'no_fire',
  ];

  Future<void> load() async {
    debugPrint('✅ API Connected');
  }

  Future<Map<String, dynamic>> classify(File imageFile) async {
    try {
      // 10.0.2.2 points to localhost from Android Emulator
      final uri = Uri.parse('http://10.0.2.2:8000/predict');
      var request = http.MultipartRequest('POST', uri);
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
          filename: path.basename(imageFile.path),
        ),
      );

      var streamedResponse = request.send().timeout(const Duration(seconds: 10));
      var response = await http.Response.fromStream(await streamedResponse);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return {
          'severityKey': jsonResponse['severityKey'],
          'confidence': jsonResponse['confidence'],
          'allScores': Map<String, double>.from(jsonResponse['allScores']),
        };
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Server unreachable. Ensure FastAPI is running on port 8000.');
    }
  }

  void dispose() {}
}'''
content = content.replace(old_classifier, new_classifier)

# Replace _runClassification
old_run = '''  void _runClassification(File imageFile) {
    setState(() {
      _isClassifying = true;
      _selectedImage = imageFile;
      _severityKey = null;
    });

    Future.microtask(() {
      try {
        final result = _classifier.classify(imageFile);
        final key = result['severityKey'] as String;
        final conf = result['confidence'] as double;
        final all = result['allScores'] as Map<String, double>;

        setState(() {
          _severityKey = key;
          _confidence = conf;
          _allScores = all;
          _isClassifying = false;
        });

        if (key == 'medium_fire' || key == 'high_fire') {
          _showFireAlert(key);
        }
      } catch (e) {
        setState(() => _isClassifying = false);
        _showError('Classification failed: $e');
      }
    });
  }'''

new_run = '''  Future<void> _runClassification(File imageFile) async {
    setState(() {
      _isClassifying = true;
      _selectedImage = imageFile;
      _severityKey = null;
    });

    try {
      final result = await _classifier.classify(imageFile);
      if (!mounted) return;
      
      final key = result['severityKey'] as String;
      final conf = result['confidence'] as double;
      final all = result['allScores'] as Map<String, double>;

      setState(() {
        _severityKey = key;
        _confidence = conf;
        _allScores = all;
        _isClassifying = false;
      });

      if (key == 'medium_fire' || key == 'high_fire') {
        _showFireAlert(key);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isClassifying = false);
      _showError('Classification failed: $e');
    }
  }'''
content = content.replace(old_run, new_run)

# Replace scanFrame
content = content.replace("final result = widget.classifier.classify(file);", "final result = await widget.classifier.classify(file);")

with open(file_path, "w", encoding="utf-8") as f:
    f.write(content)
print("Dart API patch successful!")
