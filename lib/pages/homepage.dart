// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firedisaster/pages/startpage.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:camera/camera.dart';
// import 'dart:math' as math;
// import 'dart:ui';
// import '../fire_detection_page.dart' as fire_page;
//
//
// // Existing imports
// import 'package:firedisaster/pages/mkQuiz.dart';
// import 'package:firedisaster/pages/mkInstructions.dart';
// import 'package:firedisaster/services/detector_service.dart';
// import 'package:image/image.dart' as img;
//
// // New page imports
// import 'package:firedisaster/pages/supportpage.dart';
// import 'package:firedisaster/pages/emergency_sos_page.dart';
// import 'package:firedisaster/pages/call_ambulance_page.dart';
//
// class Homepage extends StatefulWidget {
//   const Homepage({super.key});
//
//   @override
//   State<Homepage> createState() => _HomepageState();
// }
//
// class _HomepageState extends State<Homepage> with TickerProviderStateMixin {
//   late AnimationController _mainController;
//   late AnimationController _fireController;
//   late Animation<double> _pulseAnimation;
//
//   int _selectedIndex = 0;
//   final String? _uid = FirebaseAuth.instance.currentUser?.uid;
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//
//   @override
//   void initState() {
//     super.initState();
//     _mainController = AnimationController(
//         vsync: this, duration: const Duration(seconds: 2))
//       ..repeat(reverse: true);
//
//     _fireController = AnimationController(
//         vsync: this, duration: const Duration(seconds: 5))
//       ..repeat();
//
//     _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
//         CurvedAnimation(parent: _mainController, curve: Curves.easeInOut));
//   }
//
//   @override
//   void dispose() {
//     _mainController.dispose();
//     _fireController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _logout() async {
//     try {
//       await FirebaseAuth.instance.signOut();
//       if (!mounted) return;
//
//       Navigator.of(context).pushAndRemoveUntil(
//         MaterialPageRoute(builder: (context) => const WelcomePage()),
//             (Route<dynamic> route) => false,
//       );
//     } catch (e) {
//       debugPrint("Logout error: $e");
//     }
//   }
//
//   // --- UPDATED NAVIGATION LOGIC ---
//   void _onItemTapped(int index) {
//     if (index == _selectedIndex && index == 0) return; // Already on Home
//
//     HapticFeedback.mediumImpact();
//     setState(() {
//       _selectedIndex = index;
//     });
//
//     Widget? nextPage;
//     switch (index) {
//       case 1:
//         nextPage = const mkQuiz();
//         break;
//       case 2:
//       // nextPage = const MapPage(); // Add your Map page here
//         break;
//       case 3:
//         nextPage = const SupportPage();
//         break;
//       case 4:
//         nextPage = const mkInstructions();
//         break;
//     }
//
//     if (nextPage != null) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) => nextPage!),
//       ).then((_) {
//         // When the user comes back to the Home page, reset the icon highlight to Home
//         setState(() {
//           _selectedIndex = 0;
//         });
//       });
//     } else {
//       // If Home (0) is tapped, just ensure we are at index 0
//       setState(() {
//         _selectedIndex = 0;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, result) {
//         if (didPop) return;
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Please use the logout button to exit")),
//         );
//       },
//       child: Scaffold(
//         key: _scaffoldKey,
//         backgroundColor: Colors.black,
//         drawer: _buildDrawer(context),
//         body: Stack(
//           children: [
//             Container(
//               decoration: const BoxDecoration(
//                 gradient: RadialGradient(
//                     colors: [Color(0xFF4A0E0E), Colors.black], radius: 1.5),
//               ),
//             ),
//             AnimatedBuilder(
//               animation: _fireController,
//               builder: (context, child) {
//                 return CustomPaint(
//                   painter: FireBorderPainter(_fireController.value),
//                   size: Size.infinite,
//                 );
//               },
//             ),
//             AnimatedBuilder(
//               animation: _fireController,
//               builder: (context, child) => CustomPaint(
//                   painter: FireParticlePainter(_fireController.value),
//                   size: Size.infinite),
//             ),
//             SafeArea(
//               child: Column(
//                 children: [
//                   _buildAppBar(context),
//                   const SizedBox(height: 10),
//                   _buildStatusSection(),
//                   const Spacer(),
//                   const Text('OBJECT DETECTION',
//                       style: TextStyle(
//                           color: Colors.white,
//                           letterSpacing: 4,
//                           fontSize: 24,
//                           fontWeight: FontWeight.w900)),
//                   const SizedBox(height: 8),
//                   Container(height: 2, width: 40, color: Colors.orangeAccent),
//                   const Spacer(),
//                   _buildActionButton(context),
//                   const SizedBox(height: 120),
//                 ],
//               ),
//             ),
//             Positioned(
//               bottom: 20,
//               left: 15,
//               right: 15,
//               child: _buildGlassNavbar(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildGlassNavbar() {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(25),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
//         child: Container(
//           height: 70,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.07),
//             borderRadius: BorderRadius.circular(25),
//             border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.5),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               _navbarItem(0, Icons.home_filled, "Home"),
//               _navbarItem(1, Icons.assignment_outlined, "Quiz"),
//               _navbarItem(2, Icons.map_outlined, "Maps"),
//               _navbarItem(3, Icons.contact_phone_outlined, "Contacts"),
//               _navbarItem(4, Icons.local_fire_department_outlined, "Fire Prep"),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _navbarItem(int index, IconData icon, String label) {
//     bool isSelected = _selectedIndex == index;
//     return GestureDetector(
//       onTap: () => _onItemTapped(index),
//       behavior: HitTestBehavior.opaque,
//       child: SizedBox(
//         width: 65,
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               icon,
//               color: isSelected ? Colors.orangeAccent : Colors.white54,
//               size: 24,
//             ),
//             const SizedBox(height: 4),
//             Text(
//               label,
//               style: TextStyle(
//                 color: isSelected ? Colors.orangeAccent : Colors.white54,
//                 fontSize: 9,
//                 fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//               ),
//             ),
//             AnimatedContainer(
//               duration: const Duration(milliseconds: 200),
//               margin: const EdgeInsets.only(top: 4),
//               height: 3,
//               width: isSelected ? 12 : 0,
//               decoration: BoxDecoration(
//                 color: Colors.orangeAccent,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDrawer(BuildContext context) {
//     return Drawer(
//       backgroundColor: Colors.grey[900],
//       child: Column(
//         children: [
//           FutureBuilder<DocumentSnapshot>(
//             future: _uid != null
//                 ? FirebaseFirestore.instance.collection('users').doc(_uid).get()
//                 : null,
//             builder: (context, snapshot) {
//               String name = "Operator";
//               if (snapshot.hasData && snapshot.data!.exists) {
//                 name = snapshot.data!.get('name') ?? "Operator";
//               }
//               return UserAccountsDrawerHeader(
//                 decoration: const BoxDecoration(color: Color(0xFF4A0E0E)),
//                 currentAccountPicture: CircleAvatar(
//                   backgroundColor: Colors.orangeAccent,
//                   child: name == "Operator" ? const Icon(Icons.person, size: 40, color: Colors.white) : null,
//                 ),
//                 accountName: Text(
//                   name,
//                   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//                 ),
//                 accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? ""),
//               );
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.home, color: Colors.orangeAccent),
//             title: const Text("Home", style: TextStyle(color: Colors.white)),
//             onTap: () => Navigator.pop(context),
//           ),
//           ListTile(
//             leading: const Icon(Icons.support_agent, color: Colors.blueAccent),
//             title: const Text("Contact Support", style: TextStyle(color: Colors.white)),
//             onTap: () {
//               Navigator.pop(context);
//               Navigator.push(context, MaterialPageRoute(builder: (context) => const SupportPage()));
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.sos, color: Colors.redAccent),
//             title: const Text("Emergency SOS", style: TextStyle(color: Colors.white)),
//             onTap: () {
//               Navigator.pop(context);
//               Navigator.push(context, MaterialPageRoute(builder: (context) => const EmergencySosPage()));
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.medical_services, color: Colors.greenAccent),
//             title: const Text("Call Ambulance", style: TextStyle(color: Colors.white)),
//             onTap: () {
//               Navigator.pop(context);
//               Navigator.push(context, MaterialPageRoute(builder: (context) => const CallAmbulancePage()));
//             },
//           ),
//           const Divider(color: Colors.white12),
//           ListTile(
//             leading: const Icon(Icons.logout, color: Colors.redAccent),
//             title: const Text("Logout", style: TextStyle(color: Colors.white)),
//             onTap: _logout,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAppBar(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           IconButton(
//             icon: const Icon(Icons.menu, color: Colors.white, size: 28),
//             onPressed: () => _scaffoldKey.currentState?.openDrawer(),
//           ),
//           const Expanded(
//             child: Center(
//               child: Text(
//                 "DASHBOARD",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   letterSpacing: 1.2,
//                 ),
//               ),
//             ),
//           ),
//           Container(
//             height: 50,
//             width: 50,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white24, width: 1.5),
//             ),
//             child: ClipOval(
//               child: Image.asset(
//                 'assets/images/logo.jpg',
//                 fit: BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: Colors.white),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatusSection() {
//     return Container(
//       padding: const EdgeInsets.all(15),
//       margin: const EdgeInsets.symmetric(horizontal: 20),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: Colors.white10),
//       ),
//       child: Row(
//         children: [
//           _buildPulseIndicator(),
//           const SizedBox(width: 15),
//           const Text("SYSTEM READY: STANDBY",
//               style: TextStyle(
//                   color: Colors.greenAccent,
//                   fontWeight: FontWeight.bold,
//                   letterSpacing: 1.1,
//                   fontSize: 12)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPulseIndicator() {
//     return AnimatedBuilder(
//       animation: _mainController,
//       builder: (context, child) {
//         return Container(
//           width: 12,
//           height: 12,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: Colors.greenAccent,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.greenAccent.withOpacity(0.5),
//                 blurRadius: 10 * _mainController.value,
//                 spreadRadius: 5 * _mainController.value,
//               )
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildActionButton(BuildContext context) {
//     return ScaleTransition(
//       scale: _pulseAnimation,
//       child: Container(
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.orange[800]!.withOpacity(0.3),
//               blurRadius: 30,
//               spreadRadius: 5,
//             )
//           ],
//         ),
//         child: ElevatedButton(
//           onPressed: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const fire_page.HomePage(),
//               ),
//             );
//           },
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Colors.orange[800],
//             foregroundColor: Colors.white,
//             shape: const CircleBorder(),
//             padding: const EdgeInsets.all(45),
//             elevation: 10,
//           ),
//           child: const Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.radar, size: 44),
//               SizedBox(height: 8),
//               Text(
//                 "SCAN",
//                 style: TextStyle(
//                   fontWeight: FontWeight.w900,
//                   letterSpacing: 2,
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // Painters and CameraScreen remain the same...
// class FireBorderPainter extends CustomPainter {
//   final double animationValue;
//   FireBorderPainter(this.animationValue);
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final Rect rect = Offset.zero & size;
//     final paint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 6.0
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
//
//     final gradient = LinearGradient(
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//       colors: [
//         Colors.red.withOpacity(0.7),
//         Colors.orange.withOpacity(0.5),
//         Colors.redAccent.withOpacity(0.8),
//         Colors.orangeAccent.withOpacity(0.6),
//       ],
//       stops: [0.0, (math.sin(animationValue * math.pi) * 0.2) + 0.3, (math.cos(animationValue * math.pi) * 0.2) + 0.7, 1.0],
//     );
//
//     paint.shader = gradient.createShader(rect);
//     final path = Path();
//     double inset = 4.0;
//     path.addRRect(RRect.fromRectAndRadius(
//       Rect.fromLTWH(inset, inset, size.width - (inset * 2), size.height - (inset * 2)),
//       const Radius.circular(30),
//     ));
//     canvas.drawPath(path, paint);
//   }
//   @override
//   bool shouldRepaint(covariant FireBorderPainter oldDelegate) => true;
// }
//
// class FireParticlePainter extends CustomPainter {
//   final double animationValue;
//   FireParticlePainter(this.animationValue);
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()..color = Colors.orange.withOpacity(0.15);
//     final random = math.Random(42);
//     for (int i = 0; i < 25; i++) {
//       double x = random.nextDouble() * size.width;
//       double y = (size.height - (animationValue * size.height + random.nextDouble() * 300)) % size.height;
//       canvas.drawCircle(Offset(x, y), random.nextDouble() * 4, paint);
//     }
//   }
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }
//
// class CameraScreen extends StatefulWidget {
//   final CameraDescription camera;
//   const CameraScreen({super.key, required this.camera});
//
//   @override
//   State<CameraScreen> createState() => _CameraScreenState();
// }
//
// class _CameraScreenState extends State<CameraScreen> {
//   late CameraController _controller;
//   late Future<void> _initializeControllerFuture;
//   final DetectorService _detectorService = DetectorService();
//
//   bool _isDetecting = false;
//   String _detectionText = "Scanning...";
//   List<Recognition> _results = [];
//
//   @override
//   void initState() {
//     super.initState();
//
//     _controller = CameraController(widget.camera, ResolutionPreset.medium);
//
//     _initializeControllerFuture = _controller.initialize().then((_) async {
//       await _detectorService.loadModel();
//       _startDetectionLoop();
//     });
//   }
//
//   void _startDetectionLoop() {
//     _controller.startImageStream((CameraImage image) async {
//       if (_isDetecting) return;
//       _isDetecting = true;
//
//       try {
//         final results = await _detectorService.detectFire(image);
//
//         if (mounted) {
//           setState(() {
//             _results = results;
//
//             if (results.isNotEmpty) {
//               final rec = results.first;
//
//               final severity = _detectorService.calculateSeverity(
//                 rec,
//                 image.width,
//                 image.height,
//               );
//
//               _detectionText = "🔥 FIRE: $severity";
//             } else {
//               _detectionText = "SAFE";
//             }
//           });
//         }
//       } catch (e) {
//         debugPrint("Detection error: $e");
//       }
//
//       await Future.delayed(const Duration(milliseconds: 300));
//       _isDetecting = false;
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   Color _getColor(String text) {
//     if (text.contains("CRITICAL")) return Colors.red;
//     if (text.contains("HIGH")) return Colors.orange;
//     if (text.contains("MEDIUM")) return Colors.yellow;
//     if (text.contains("LOW")) return Colors.green;
//     if (text.contains("FIRE")) return Colors.redAccent;
//     return Colors.greenAccent;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: FutureBuilder<void>(
//         future: _initializeControllerFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.done) {
//             return Stack(
//               children: [
//                 Center(child: CameraPreview(_controller)),
//
//                 // 🔥 Bounding Boxes
//                 ..._results.map((rec) {
//                   final box = rec.boundingBox;
//
//                   return Positioned(
//                     left: box.left,
//                     top: box.top,
//                     width: box.width,
//                     height: box.height,
//                     child: Container(
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.red, width: 2),
//                       ),
//                     ),
//                   );
//                 }),
//
//                 // 🔥 Status Text
//                 Positioned(
//                   bottom: 80,
//                   left: 20,
//                   right: 20,
//                   child: Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.black.withValues(alpha: 0.6),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       _detectionText,
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: _getColor(_detectionText),
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 Positioned(
//                   top: 50,
//                   left: 20,
//                   child: IconButton(
//                     icon: const Icon(Icons.arrow_back, color: Colors.white),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ),
//               ],
//             );
//           }
//           return const Center(
//             child: CircularProgressIndicator(color: Colors.red),
//           );
//         },
//       ),
//     );
//   }
// }
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firedisaster/pages/startpage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:firedisaster/fire_detection_page.dart' as fire_page;
import 'dart:math' as math;
import 'dart:ui';

// Existing imports
import 'package:firedisaster/pages/mkQuiz.dart';
import 'package:firedisaster/pages/mkInstructions.dart';
import 'package:firedisaster/services/detector_service.dart';
import 'package:image/image.dart' as img;

// New page imports
import 'package:firedisaster/pages/supportpage.dart';
import 'package:firedisaster/pages/emergency_sos_page.dart';
import 'package:firedisaster/pages/call_ambulance_page.dart';
// import '../fire_detection_page.dart';
class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _fireController;
  late Animation<double> _pulseAnimation;

  int _selectedIndex = 0;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _mainController = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);

    _fireController = AnimationController(
        vsync: this, duration: const Duration(seconds: 5))
      ..repeat();

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
        CurvedAnimation(parent: _mainController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _mainController.dispose();
    _fireController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const WelcomePage()),
            (Route<dynamic> route) => false,
      );
    } catch (e) {
      debugPrint("Logout error: $e");
    }
  }

  // --- UPDATED NAVIGATION LOGIC ---
  void _onItemTapped(int index) {
    if (index == _selectedIndex && index == 0) return; // Already on Home

    HapticFeedback.mediumImpact();
    setState(() {
      _selectedIndex = index;
    });

    Widget? nextPage;
    switch (index) {
      case 1:
        nextPage = const mkQuiz();
        break;
      case 2:
      // nextPage = const MapPage(); // Add your Map page here
        break;
      case 3:
        nextPage = const SupportPage();
        break;
      case 4:
        nextPage = const mkInstructions();
        break;
    }

    if (nextPage != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => nextPage!),
      ).then((_) {
        // When the user comes back to the Home page, reset the icon highlight to Home
        setState(() {
          _selectedIndex = 0;
        });
      });
    } else {
      // If Home (0) is tapped, just ensure we are at index 0
      setState(() {
        _selectedIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please use the logout button to exit")),
        );
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.black,
        drawer: _buildDrawer(context),
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                    colors: [Color(0xFF4A0E0E), Colors.black], radius: 1.5),
              ),
            ),
            AnimatedBuilder(
              animation: _fireController,
              builder: (context, child) {
                return CustomPaint(
                  painter: FireBorderPainter(_fireController.value),
                  size: Size.infinite,
                );
              },
            ),
            AnimatedBuilder(
              animation: _fireController,
              builder: (context, child) => CustomPaint(
                  painter: FireParticlePainter(_fireController.value),
                  size: Size.infinite),
            ),
            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context),
                  const SizedBox(height: 10),
                  _buildStatusSection(),
                  const Spacer(),
                  const Text('OBJECT DETECTION',
                      style: TextStyle(
                          color: Colors.white,
                          letterSpacing: 4,
                          fontSize: 24,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Container(height: 2, width: 40, color: Colors.orangeAccent),
                  const Spacer(),
                  _buildActionButton(context),
                  const SizedBox(height: 120),
                ],
              ),
            ),
            Positioned(
              bottom: 20,
              left: 15,
              right: 15,
              child: _buildGlassNavbar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassNavbar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _navbarItem(0, Icons.home_filled, "Home"),
              _navbarItem(1, Icons.assignment_outlined, "Quiz"),
              _navbarItem(2, Icons.map_outlined, "Maps"),
              _navbarItem(3, Icons.contact_phone_outlined, "Contacts"),
              _navbarItem(4, Icons.local_fire_department_outlined, "Fire Prep"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navbarItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 65,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.orangeAccent : Colors.white54,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.orangeAccent : Colors.white54,
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(top: 4),
              height: 3,
              width: isSelected ? 12 : 0,
              decoration: BoxDecoration(
                color: Colors.orangeAccent,
                borderRadius: BorderRadius.circular(2),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.grey[900],
      child: Column(
        children: [
          FutureBuilder<DocumentSnapshot>(
            future: _uid != null
                ? FirebaseFirestore.instance.collection('users').doc(_uid).get()
                : null,
            builder: (context, snapshot) {
              String name = "Operator";
              if (snapshot.hasData && snapshot.data!.exists) {
                name = snapshot.data!.get('name') ?? "Operator";
              }
              return UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Color(0xFF4A0E0E)),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.orangeAccent,
                  child: name == "Operator" ? const Icon(Icons.person, size: 40, color: Colors.white) : null,
                ),
                accountName: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? ""),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Colors.orangeAccent),
            title: const Text("Home", style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.support_agent, color: Colors.blueAccent),
            title: const Text("Contact Support", style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SupportPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.sos, color: Colors.redAccent),
            title: const Text("Emergency SOS", style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const EmergencySosPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.medical_services, color: Colors.greenAccent),
            title: const Text("Call Ambulance", style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const CallAmbulancePage()));
            },
          ),
          const Divider(color: Colors.white12),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text("Logout", style: TextStyle(color: Colors.white)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 28),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          const Expanded(
            child: Center(
              child: Text(
                "DASHBOARD",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24, width: 1.5),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          _buildPulseIndicator(),
          const SizedBox(width: 15),
          const Text("SYSTEM READY: STANDBY",
              style: TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                  fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildPulseIndicator() {
    return AnimatedBuilder(
      animation: _mainController,
      builder: (context, child) {
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.greenAccent,
            boxShadow: [
              BoxShadow(
                color: Colors.greenAccent.withOpacity(0.5),
                blurRadius: 10 * _mainController.value,
                spreadRadius: 5 * _mainController.value,
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.orange[800]!.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 5,
            )
          ],
        ),
        child: ElevatedButton(
          onPressed: () async {
            final cameras = await availableCameras();
            if (context.mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const fire_page.HomePage(),
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange[800],
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(45),
            elevation: 10,
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.radar, size: 44),
              SizedBox(height: 8),
              Text(
                "SCAN",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Painters and CameraScreen remain the same...
class FireBorderPainter extends CustomPainter {
  final double animationValue;
  FireBorderPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.red.withOpacity(0.7),
        Colors.orange.withOpacity(0.5),
        Colors.redAccent.withOpacity(0.8),
        Colors.orangeAccent.withOpacity(0.6),
      ],
      stops: [0.0, (math.sin(animationValue * math.pi) * 0.2) + 0.3, (math.cos(animationValue * math.pi) * 0.2) + 0.7, 1.0],
    );

    paint.shader = gradient.createShader(rect);
    final path = Path();
    double inset = 4.0;
    path.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, size.width - (inset * 2), size.height - (inset * 2)),
      const Radius.circular(30),
    ));
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(covariant FireBorderPainter oldDelegate) => true;
}

class FireParticlePainter extends CustomPainter {
  final double animationValue;
  FireParticlePainter(this.animationValue);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.orange.withOpacity(0.15);
    final random = math.Random(42);
    for (int i = 0; i < 25; i++) {
      double x = random.nextDouble() * size.width;
      double y = (size.height - (animationValue * size.height + random.nextDouble() * 300)) % size.height;
      canvas.drawCircle(Offset(x, y), random.nextDouble() * 4, paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;
  const CameraScreen({super.key, required this.camera});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  final DetectorService _detectorService = DetectorService();

  bool _isDetecting = false;
  String _detectionText = "Scanning...";
  List<Recognition> _results = [];

  @override
  void initState() {
    super.initState();

    _controller = CameraController(widget.camera, ResolutionPreset.medium);

    _initializeControllerFuture = _controller.initialize().then((_) async {
      await _detectorService.loadModel();
      _startDetectionLoop();
    });
  }

  void _startDetectionLoop() {
    _controller.startImageStream((CameraImage image) async {
      if (_isDetecting) return;
      _isDetecting = true;

      try {
        final results = await _detectorService.detectFire(image);

        if (mounted) {
          setState(() {
            _results = results;

            if (results.isNotEmpty) {
              final rec = results.first;

              final severity = _detectorService.calculateSeverity(
                rec,
                image.width,
                image.height,
              );

              _detectionText = "🔥 FIRE: $severity";
            } else {
              _detectionText = "SAFE";
            }
          });
        }
      } catch (e) {
        debugPrint("Detection error: $e");
      }

      await Future.delayed(const Duration(milliseconds: 300));
      _isDetecting = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getColor(String text) {
    if (text.contains("CRITICAL")) return Colors.red;
    if (text.contains("HIGH")) return Colors.orange;
    if (text.contains("MEDIUM")) return Colors.yellow;
    if (text.contains("LOW")) return Colors.green;
    if (text.contains("FIRE")) return Colors.redAccent;
    return Colors.greenAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              children: [
                Center(child: CameraPreview(_controller)),

                // 🔥 Bounding Boxes
                ..._results.map((rec) {
                  final box = rec.boundingBox;

                  return Positioned(
                    left: box.left,
                    top: box.top,
                    width: box.width,
                    height: box.height,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red, width: 2),
                      ),
                    ),
                  );
                }),

                // 🔥 Status Text
                Positioned(
                  bottom: 80,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _detectionText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _getColor(_detectionText),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: 50,
                  left: 20,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            );
          }
          return const Center(
            child: CircularProgressIndicator(color: Colors.red),
          );
        },
      ),
    );
  }
}