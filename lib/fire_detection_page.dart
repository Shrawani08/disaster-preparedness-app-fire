import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';
import 'package:firedisaster/screens/room_input_screen.dart';

// ─── Entry Point ────────────────────────────────────────────────────────────
late List<CameraDescription> cameras;

// ─── Severity Config ─────────────────────────────────────────────────────────
class SeverityInfo {
  final String label;
  final Color color;
  final IconData icon;
  final String message;

  const SeverityInfo({
    required this.label,
    required this.color,
    required this.icon,
    required this.message,
  });
}

const Map<String, SeverityInfo> kSeverityMap = {
  'no_fire': SeverityInfo(
    label: 'No Fire',
    color: Color(0xFF00C853),
    icon: Icons.check_circle_outline,
    message: 'Area is clear. No fire detected.',
  ),
  'low_fire': SeverityInfo(
    label: 'Low Fire',
    color: Color(0xFFFFD600),
    icon: Icons.warning_amber_outlined,
    message: 'Low fire risk detected. Stay alert.',
  ),
  'medium_fire': SeverityInfo(
    label: 'Medium Fire',
    color: Color(0xFFFF6D00),
    icon: Icons.local_fire_department_outlined,
    message: 'Medium fire detected! Take precautions.',
  ),
  'high_fire': SeverityInfo(
    label: 'HIGH FIRE',
    color: Color(0xFFD50000),
    icon: Icons.local_fire_department,
    message: 'HIGH FIRE RISK! Evacuate immediately!',
  ),
};

// ─── API Classifier ────────────────────────────────────────────────────────
class FireClassifier {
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
      // Replace with your machine's LAN IP  (e.g. 192.168.1.42)
      final uri = Uri.parse('http://192.168.193.40:8000/detect');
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
        final jsonResponse = json.decode(response.body) as Map<String, dynamic>;
        final label = jsonResponse['label'] as String? ?? 'no_fire';
        // Validate that the server returned a known label
        const validLabels = {'high_fire', 'medium_fire', 'low_fire', 'no_fire'};
        return {
          'label': validLabels.contains(label) ? label : 'no_fire',
        };
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Server unreachable. Ensure FastAPI is running on port 8000.');
    }
  }

  void dispose() {}
}

// ─── Home Page ────────────────────────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final FireClassifier _classifier = FireClassifier();
  late AnimationController _pulseController;

  bool _modelLoaded = false;
  bool _isClassifying = false;
  String? _severityKey;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      await _classifier.load();
      setState(() => _modelLoaded = true);
    } catch (e) {
      _showError('Failed to load model: $e');
    }
  }

  // ── Camera: live feed ──────────────────────────────────────────────────────
  Future<void> _openLiveCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      _showError('Camera permission denied');
      return;
    }
    if (!mounted) return;
    final result = await Navigator.push<File>(
      context,
      MaterialPageRoute(
        builder: (_) => LiveCameraPage(classifier: _classifier),
      ),
    );
    if (result != null) _runClassification(result);
  }

  // ── Image picker: gallery / photo ─────────────────────────────────────────
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    _runClassification(File(picked.path));
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      _showError('Camera permission denied');
      return;
    }
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked == null) return;
    _runClassification(File(picked.path));
  }

  // ── Run classifier ────────────────────────────────────────────────────────
  Future<void> _runClassification(File imageFile) async {
    setState(() {
      _isClassifying = true;
      _selectedImage = imageFile;
      _severityKey = null;
    });

    try {
      final result = await _classifier.classify(imageFile);
      if (!mounted) return;

      final key = result['label'] as String? ?? 'no_fire';

      setState(() {
        _severityKey = key;
        _isClassifying = false;
      });

      // Show alert dialog for medium/high fire
      if (key == 'medium_fire' || key == 'high_fire') {
        _showFireAlert(key);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isClassifying = false);
      _showError('Classification failed: $e');
    }
  }

  // ── Alert dialog ──────────────────────────────────────────────────────────
  void _showFireAlert(String severityKey) {
    final info = kSeverityMap[severityKey]!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: info.color, width: 2),
        ),
        title: Row(
          children: [
            Icon(info.icon, color: info.color, size: 28),
            const SizedBox(width: 10),
            Text(
              info.label,
              style: TextStyle(
                color: info.color,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Text(
          info.message,
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ACKNOWLEDGE',
                style: TextStyle(color: info.color, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red[900],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _classifier.dispose();
    super.dispose();
  }

  // ── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final info = _severityKey != null ? kSeverityMap[_severityKey!] : null;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Icon(Icons.local_fire_department,
                color: Colors.orange[700], size: 26),
            const SizedBox(width: 8),
            const Text(
              'Fire Detect',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _modelLoaded
                  ? Colors.green.withOpacity(0.15)
                  : Colors.red.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _modelLoaded ? Colors.green : Colors.red,
                width: 1,
              ),
            ),
            child: Text(
              _modelLoaded ? 'API Ready' : 'Connecting...',
              style: TextStyle(
                color: _modelLoaded ? Colors.green : Colors.red,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Image preview area ─────────────────────────────────────────
            Expanded(
              child: _buildPreviewArea(info),
            ),

            // ── Result card ────────────────────────────────────────────────
            if (_severityKey != null && info != null)
              _buildResultCard(info),

            // ── Action buttons ─────────────────────────────────────────────
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewArea(SeverityInfo? info) {
    if (_isClassifying) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                color: Colors.orange[700],
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Analysing image...',
                style: TextStyle(color: Colors.white54, fontSize: 14)),
          ],
        ),
      );
    }

    if (_selectedImage == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (_, __) => Opacity(
                opacity: 0.4 + _pulseController.value * 0.4,
                child: Icon(
                  Icons.local_fire_department,
                  size: 90,
                  color: Colors.orange[800],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No image selected',
              style: TextStyle(color: Colors.white38, fontSize: 15),
            ),
            const SizedBox(height: 6),
            const Text(
              'Use the buttons below to scan for fire',
              style: TextStyle(color: Colors.white24, fontSize: 12),
            ),
          ],
        ),
      );
    }

    // Show image with severity border
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: info?.color ?? Colors.white24,
          width: 2.5,
        ),
        boxShadow: info != null
            ? [
          BoxShadow(
            color: info.color.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          )
        ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.file(
          _selectedImage!,
          fit: BoxFit.cover,
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildResultCard(SeverityInfo info) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: info.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: info.color.withOpacity(0.4), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(info.icon, color: info.color, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.label,
                  style: TextStyle(
                    color: info.color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  info.message,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        children: [
          // ── Live camera ────────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _modelLoaded && !_isClassifying
                  ? _openLiveCamera
                  : null,
              icon: const Icon(Icons.videocam_outlined),
              label: const Text(
                'LIVE CAMERA SCAN',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[800],
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.orange.withOpacity(0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // ── Photo + Gallery row ───────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _modelLoaded && !_isClassifying
                        ? _takePhoto
                        : null,
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('PHOTO',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _modelLoaded && !_isClassifying
                        ? _pickImage
                        : null,
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text('GALLERY',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Live Camera Page ─────────────────────────────────────────────────────────
class LiveCameraPage extends StatefulWidget {
  final FireClassifier classifier;
  const LiveCameraPage({super.key, required this.classifier});

  @override
  State<LiveCameraPage> createState() => _LiveCameraPageState();
}

class _LiveCameraPageState extends State<LiveCameraPage> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isScanning = false;
  bool _navigatedToRoomInput = false;
  String? _liveSeverityKey;
  String _statusMessage = 'Initializing…';
  bool _serverError = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (cameras.isEmpty) {
      if (mounted) Navigator.pop(context);
      return;
    }
    _controller = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    try {
      await _controller!.initialize();
      setState(() => _isInitialized = true);
      _startAutoScan();
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  void _startAutoScan() {
    // Fire the first scan immediately so the UI gets a real label right away.
    _scanFrame();
    Future.doWhile(() async {
      if (!mounted || _controller == null) return false;
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return false;
      await _scanFrame();
      return mounted;
    });
  }

  Future<void> _scanFrame() async {
    if (_isScanning || _navigatedToRoomInput || _controller == null || !_controller!.value.isInitialized) {
      return;
    }
    _isScanning = true;
    try {
      final xFile = await _controller!.takePicture();
      final file = File(xFile.path);

      // ── POST to /detect as multipart ────────────────────────────────────
      final uri = Uri.parse('http://192.168.193.40:8000/detect');
      final request = http.MultipartRequest('POST', uri);
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          filename: path.basename(file.path),
        ),
      );
      final streamedResponse = await request.send()
          .timeout(const Duration(seconds: 10));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonBody = json.decode(response.body) as Map<String, dynamic>;
        final label = jsonBody['label'] as String? ?? 'no_fire';
        if (mounted) {
          setState(() {
            _liveSeverityKey = label;
            _serverError = false;
            _statusMessage = 'Scanning…';
          });
          _handleFireLabel(label);
        }
      } else {
        if (mounted) {
          setState(() {
            _serverError = true;
            _statusMessage = 'Server error: ${response.statusCode}';
          });
        }
      }
    } catch (e) {
      debugPrint('_scanFrame error: $e');
      if (mounted) {
        setState(() {
          _serverError = true;
          _statusMessage = 'Cannot reach server';
        });
      }
    }
    _isScanning = false;
  }

  /// Drives the UI based on the label received from the server.
  ///   high_fire   → red full-screen alert overlay + navigate to room input
  ///   medium_fire → orange warning banner (SnackBar)
  ///   low_fire    → yellow caution indicator (SnackBar)
  ///   no_fire     → green all-clear (no popup; live status bar updates silently)
  void _handleFireLabel(String label) {
    if (!mounted) return;
    switch (label) {
      case 'high_fire':
        if (!_navigatedToRoomInput) {
          _showFullScreenAlert(label);
          _showQuickAlert();
          _navigatedToRoomInput = true;
          _navigateToRoomInput();
        }
        break;
      case 'medium_fire':
        _showBanner(
          '⚠️ MEDIUM FIRE DETECTED — Take precautions!',
          const Color(0xFFFF6D00),
        );
        break;
      case 'low_fire':
        _showBanner(
          '🔶 Low fire risk detected. Stay alert.',
          const Color(0xFFFFD600),
        );
        break;
      case 'no_fire':
      default:
        // Status bar already shows the green all-clear via setState.
        break;
    }
  }

  void _showFullScreenAlert(String severityKey) {
    final info = kSeverityMap[severityKey]!;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                info.color.withOpacity(0.95),
                Colors.black,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(info.icon, color: Colors.white, size: 90),
                const SizedBox(height: 24),
                Text(
                  info.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  info.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: info.color,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('ACKNOWLEDGE',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBanner(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _navigateToRoomInput() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RoomInputScreen(),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          _navigatedToRoomInput = false;
        });
      }
    });
  }

  // Capture and return image to home page
  Future<void> _captureAndReturn() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      final xFile = await _controller!.takePicture();
      if (mounted) Navigator.pop(context, File(xFile.path));
    } catch (e) {
      debugPrint('Capture error: $e');
    }
  }

  void _showQuickAlert() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.local_fire_department, color: Colors.white),
            SizedBox(width: 8),
            Text('⚠️ HIGH FIRE DETECTED!',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.red[900],
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = _liveSeverityKey != null ? kSeverityMap[_liveSeverityKey!] : null;

    // Determine status bar content
    final Color statusColor;
    final IconData statusIcon;
    final String statusText;
    if (_serverError) {
      statusColor = Colors.red;
      statusIcon = Icons.wifi_off;
      statusText = _statusMessage;
    } else if (info != null) {
      statusColor = info.color;
      statusIcon = info.icon;
      statusText = info.label;
    } else {
      statusColor = Colors.white38;
      statusIcon = Icons.radar;
      statusText = _statusMessage;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Camera preview ───────────────────────────────────────────
          if (_isInitialized && _controller != null)
            CameraPreview(_controller!)
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            ),

          // ── Always-visible status bar ────────────────────────────────
          Positioned(
            top: 60,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor, width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(statusIcon, color: statusColor, size: 22),
                      const SizedBox(width: 8),
                      Text(statusText,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  if (_isScanning)
                    SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: statusColor.withOpacity(0.7),
                      ),
                    )
                  else
                    Icon(statusIcon, color: statusColor.withOpacity(0.7), size: 18),
                ],
              ),
            ),
          ),

          // ── Bottom controls ──────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Back
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 22),
                    ),
                  ),

                  // Capture shutter
                  GestureDetector(
                    onTap: _captureAndReturn,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.orange[700],
                        border:
                        Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white, size: 30),
                    ),
                  ),

                  // Placeholder for symmetry
                  const SizedBox(width: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}