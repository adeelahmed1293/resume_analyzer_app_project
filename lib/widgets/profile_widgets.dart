import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/firebase_auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/resume_analysis_screen.dart'; // Ensure you create this file
import 'package:fluttertoast/fluttertoast.dart';

class ProfileWidgets {
  static Widget buildProfileSidebar({
    required BuildContext context,
    required dynamic user,
    required FirebaseAuthService authService,
    required VoidCallback onClose,
  }) {
    const Color primaryColor = Color(0xFF7C4DFF);
    const Color darkText = Color(0xFF2D3142);
    const Color bgColor = Color(0xFFF8F9FE);

    return Container(
      height: double.infinity,
      decoration: const BoxDecoration(
        color: bgColor,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 40, offset: Offset(10, 0))],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // 1. HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("NEXUS AI", style: TextStyle(color: darkText, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                  IconButton(onPressed: onClose, icon: const Icon(Icons.keyboard_backspace_rounded, color: darkText)),
                ],
              ),
            ),

            // 2. PRIMARY ACTION: RESUME ANALYSIS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: InkWell(
                onTap: () {
                  onClose();
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeAnalysisScreen()));
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: darkText, // Dark Navy for a professional "Tool" feel
                    boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.document_scanner_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 12),
                      Text(
                        "RESUME ANALYSIS",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text("RECENT CHATS", style: TextStyle(color: Colors.black26, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              ),
            ),

            Expanded(child: _buildCharmingHistory()),

            _buildPerfectionistFooter(context, user, authService),
          ],
        ),
      ),
    );
  }

  static Widget _buildCharmingHistory() {
    final List<String> chats = ["Brand Identity Brainstorm", "Flutter Optimization Tips", "Project X Summary"];
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 15),
      itemCount: chats.length,
      itemBuilder: (context, index) => ListTile(
        dense: true,
        leading: const Icon(Icons.notes_rounded, size: 18, color: Colors.black38),
        title: Text(chats[index], style: const TextStyle(color: Color(0xFF2D3142), fontWeight: FontWeight.w500, fontSize: 14)),
        onTap: () {},
      ),
    );
  }

  static Widget _buildPerfectionistFooter(BuildContext context, dynamic user, FirebaseAuthService authService) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1)))),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _showComingSoon("Edit Profile"),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFF0EDFF),
                    backgroundImage: (user?.photoURL != null) ? NetworkImage(user.photoURL!) : null,
                    child: (user?.photoURL == null) ? const Icon(Icons.person_rounded, color: Color(0xFF7C4DFF)) : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.displayName ?? "Nexus User", style: const TextStyle(color: Color(0xFF2D3142), fontWeight: FontWeight.w900, fontSize: 13)),
                        Text(user?.email ?? "Pro Member", style: TextStyle(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => _handleSignOut(context, authService),
            icon: const Icon(Icons.power_settings_new_rounded, color: Colors.redAccent, size: 22),
          ),
        ],
      ),
    );
  }

  static void _showComingSoon(String feature) {
    Fluttertoast.showToast(msg: "$feature coming soon!", backgroundColor: const Color(0xFF2D3142), textColor: Colors.white);
  }

  static Future<void> _handleSignOut(BuildContext context, FirebaseAuthService authService) async {
    final bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text("SIGN OUT", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
        content: const Text("Confirm logout from Nexus AI?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("CANCEL", style: TextStyle(color: Colors.grey, fontSize: 12))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("LOGOUT", style: TextStyle(color: Colors.redAccent, fontSize: 12))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await authService.signOut();
      if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
    }
  }
}