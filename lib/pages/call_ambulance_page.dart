import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CallAmbulancePage extends StatefulWidget {
  const CallAmbulancePage({super.key});

  @override
  State<CallAmbulancePage> createState() => _CallAmbulancePageState();
}

class _CallAmbulancePageState extends State<CallAmbulancePage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060907), // Deep charcoal base
      body: Stack(
        children: [
          // Fixed Background Glow Logic
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // Using BoxShadow for the "Glow" to avoid filter errors
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.15),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  _buildHeader(context),
                  const Spacer(),

                  // Central Identity Section
                  _buildEmergencyIcon(),

                  const SizedBox(height: 48),
                  const Text(
                    "EMERGENCY DISPATCH",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Tap below to initiate an immediate call.\nDispatch will receive your current GPS data.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),

                  _buildStatusBadge(),

                  const Spacer(),

                  // Pulsing Call Button
                  _buildCallButton(),

                  const SizedBox(height: 24),
                  const Text(
                    "DIRECT LINE TO 102 EMERGENCY SERVICES",
                    style: TextStyle(
                      color: Colors.white24,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white70, size: 20),
        ),
        const Text(
          "MEDICAL ASSISTANCE",
          style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildEmergencyIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer decorative ring
        Container(
          height: 160,
          width: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.1)),
          ),
        ),
        // Icon Container
        Container(
          height: 110,
          width: 110,
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3), width: 1.5),
          ),
          child: const Icon(Icons.emergency_rounded, size: 50, color: Color(0xFF10B981)),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withOpacity(0.08),
        borderRadius: BorderRadius.circular(100),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt, color: Color(0xFF10B981), size: 14),
          SizedBox(width: 6),
          Text(
            "PRIORITY DISPATCH ACTIVE",
            style: TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _buildCallButton() {
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.04).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: GestureDetector(
        onTap: () => launchUrl(Uri.parse("tel:102")),
        child: Container(
          width: double.infinity,
          height: 75,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF10B981), Color(0xFF059669)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withOpacity(0.4),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              "CALL AMBULANCE",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}