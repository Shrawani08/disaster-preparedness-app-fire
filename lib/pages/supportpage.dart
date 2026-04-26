import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  Future<void> _contactSupport(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("Error launching URL: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          "HELP & SUPPORT",
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontWeight: FontWeight.w800,
            fontSize: 16,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF), // Pure White
              Color(0xFF7FD0E3), // Soft Blue-Grey
              Color(0xFF1EA5BC), // Very Light Lavender
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            children: [
              const SizedBox(height: 40),
              _buildHeroSection(),
              const SizedBox(height: 50),

              // 1. Fire Brigade
              _buildActionCard(
                context,
                icon: Icons.fire_truck_rounded,
                title: "Fire Brigade",
                subtitle: "Immediate fire emergency",
                detail: "101",
                color: Colors.redAccent,
                onTap: () => _contactSupport("tel:101"),
              ),

              // 2. Police
              _buildActionCard(
                context,
                icon: Icons.local_police_rounded,
                title: "Police",
                subtitle: "Law enforcement & security",
                detail: "100",
                color: Colors.blue.shade700,
                onTap: () => _contactSupport("tel:100"),
              ),

              // 3. Disaster Management
              _buildActionCard(
                context,
                icon: Icons.warning_rounded,
                title: "Disaster Management",
                subtitle: "Regional relief services",
                detail: "1078 / 108",
                color: Colors.orange.shade800,
                onTap: () => _contactSupport("tel:108"),
              ),

              // 4. National Disaster Control Room
              _buildActionCard(
                context,
                icon: Icons.hub_rounded,
                title: "National Disaster Control Room",
                subtitle: "Central coordination unit",
                detail: "1070",
                color: Colors.teal,
                onTap: () => _contactSupport("tel:1070"),
              ),

              // 5. District Emergency Helpline
              _buildActionCard(
                context,
                icon: Icons.location_city_rounded,
                title: "District Emergency Helpline",
                subtitle: "Local district support",
                detail: "1077",
                color: Colors.indigo,
                onTap: () => _contactSupport("tel:1077"),
              ),

              // Original Email Support
              _buildActionCard(
                context,
                icon: Icons.alternate_email_rounded,
                title: "Email Support",
                subtitle: "Response within 24 hours",
                detail: "support@firedisaster.com",
                color: Colors.blueAccent,
                onTap: () => _contactSupport("mailto:support@firedisaster.com"),
              ),

              const SizedBox(height: 30),
              const Center(
                child: Text(
                  "Version 3.1.2 • Secure Connection",
                  style: TextStyle(color: Colors.black26, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.forum_rounded, size: 50, color: Color(0xFF4F5B93)),
        ),
        const SizedBox(height: 24),
        const Text(
          "How can we help you?",
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          "Our dedicated team is ready to assist\nyou with any system inquiries.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black45,
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required String detail,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF2D3142),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.black38, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail,
                        style: TextStyle(
                          color: color.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.black12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}