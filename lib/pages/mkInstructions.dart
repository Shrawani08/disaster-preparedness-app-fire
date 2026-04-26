import 'dart:ui';
import 'package:flutter/material.dart';


class mkInstructions extends StatefulWidget {
  const mkInstructions({super.key});


  @override
  State<mkInstructions> createState() => _mkInstructionsState();
}


class _mkInstructionsState extends State<mkInstructions> with TickerProviderStateMixin {
  late AnimationController _fadeController;


  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeController.forward();


    // Trigger the professional alert box after the screen builds
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWarningPopup();
    });
  }


  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }


  /// Professional Managed Alert Box
  void _showWarningPopup() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Warning",
      barrierColor: Colors.black.withOpacity(0.75),
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        final curvedValue = Curves.easeOutBack.transform(anim1.value);
        return Transform.scale(
          scale: 0.85 + (curvedValue * 0.15),
          child: Opacity(
            opacity: anim1.value.clamp(0.0, 1.0),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: AlertDialog(
                backgroundColor: const Color(0xFF1E1E1E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
                ),
                contentPadding: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent.withOpacity(0.05),
                        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.orangeAccent.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.shield_outlined, color: Colors.orangeAccent, size: 36),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "SAFETY PROTOCOL",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                letterSpacing: 2.0),
                          ),
                        ],
                      ),
                    ),
                    // Body Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                      child: Text(
                        "To ensure your safety and the safety of others, please review these emergency procedures thoroughly before proceeding.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ),
                    // Professional Call-to-Action Button
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE65100), Color(0xFFFF9800)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orangeAccent.withOpacity(0.2),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            "I UNDERSTAND",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }


  void _showFullScreenImage(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withOpacity(0.9),
        pageBuilder: (context, _, __) => Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Center(
            child: Hero(
              tag: 'pass_image',
              child: InteractiveViewer(child: Image.asset('assets/images/pass.jpg')),
            ),
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.0)),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.6),
              radius: 1.3,
              colors: [Color(0xFF3B0000), Color(0xFF000000)],
            ),
          ),
          child: Column(
            children: [
              _buildCustomAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle("IMMEDIATE ACTION STEPS"),
                      _buildStep("1", "Identify Alarm", "Recognize alarms. Alert others immediately.", Icons.campaign),
                      _buildStep("2", "Evacuate", "Use stairs. Avoid lifts at all costs.", Icons.exit_to_app),
                      _buildStep("3", "Response Team", "Fire Wardens report to stations.", Icons.admin_panel_settings),
                      _buildStep("4", "Safety Systems", "Use extinguishers if safe.", Icons.fire_extinguisher, isLast: true),


                      const SizedBox(height: 30),
                      _buildSectionTitle("FIRE SAFETY: DO'S & DON'TS"),
                      _buildDosAndDonts(),


                      const SizedBox(height: 30),
                      _buildSectionTitle("OPERATING METHOD (P.A.S.S.)"),
                      _buildPassImageCard(),


                      const SizedBox(height: 20),
                      _buildPassGrid(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
              _buildBottomButton(context),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildCustomAppBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10, bottom: 20, left: 15, right: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF8B0000).withOpacity(0.85),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(35)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 15)],
      ),
      child: Row(
        children: [
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20)),
          const Text("Emergency Protocol", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 0.5)),
        ],
      ),
    );
  }


  Widget _buildStep(String num, String title, String desc, IconData icon, {bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFB71C1C), Color(0xFF8B0000)]),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(num, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: Colors.white.withOpacity(0.1))),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 5),
                        Text(desc, style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.4)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(icon, color: Colors.white10, size: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildDosAndDonts() {
    return Row(
      children: [
        Expanded(child: _buildActionBox("DO'S", ["Stay calm", "Close doors", "Use stairs"], Colors.greenAccent, Icons.verified_user)),
        const SizedBox(width: 12),
        Expanded(child: _buildActionBox("DON'TS", ["No elevators", "No items", "No hiding"], Colors.redAccent, Icons.gpp_bad)),
      ],
    );
  }


  Widget _buildActionBox(String title, List<String> items, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.12), color.withOpacity(0.02)],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13)),
            ],
          ),
          const Divider(color: Colors.white10, height: 20),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text("• $item", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w400)),
          )),
        ],
      ),
    );
  }


  Widget _buildPassImageCard() {
    return Center(
      child: GestureDetector(
        onTap: () => _showFullScreenImage(context),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 20, spreadRadius: 2)],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Image.asset('assets/images/pass.jpg', height: 190, width: double.infinity, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }


  Widget _buildPassGrid() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          _buildPassRow("P", "PULL", "the pin.", Colors.blueAccent),
          _buildPassRow("A", "AIM", "at base of fire.", Colors.orangeAccent),
          _buildPassRow("S", "SQUEEZE", "the handle.", Colors.greenAccent),
          _buildPassRow("S", "SWEEP", "side to side.", Colors.purpleAccent),
        ],
      ),
    );
  }


  Widget _buildPassRow(String letter, String title, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.5)),
            ),
            alignment: Alignment.center,
            child: Text(letter, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 15, color: Colors.white),
                children: [
                  TextSpan(text: "$title: ", style: const TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: desc, style: const TextStyle(color: Colors.white60)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 15),
      child: Text(title, style: TextStyle(color: Colors.white.withOpacity(0.5), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 2.0)),
    );
  }


  Widget _buildBottomButton(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(25, 15, 25, MediaQuery.of(context).padding.bottom + 20),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF8B0000),
          minimumSize: const Size(double.infinity, 65),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          elevation: 10,
          shadowColor: const Color(0xFF8B0000).withOpacity(0.6),
        ),
        child: const Text("I ACKNOWLEDGE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
    );
  }
}
