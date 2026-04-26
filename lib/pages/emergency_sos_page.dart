import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencySosPage extends StatelessWidget {
  const EmergencySosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("EMERGENCY SOS", style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red[900],
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 100, color: Colors.redAccent),
            const SizedBox(height: 30),
            const Text(
              "IMMEDIATE DANGER?",
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              child: Text(
                "Pressing the button below will immediately dial emergency services.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 50),
            GestureDetector(
              onTap: () => launchUrl(Uri.parse("tel:112 ")),
              child: Container(
                height: 180,
                width: 180,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.red.withOpacity(0.5), blurRadius: 40, spreadRadius: 10),
                  ],
                  border: Border.all(color: Colors.white, width: 5),
                ),
                child: const Center(
                  child: Text(
                    "SOS",
                    style: TextStyle(color: Colors.white, fontSize: 40),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}