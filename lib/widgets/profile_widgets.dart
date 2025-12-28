import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/firebase_auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/resume_analysis_screen.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer' as developer;

class ProfileWidgets {
  static const String _logTag = 'ProfileWidgets';

  static Widget buildProfileSidebar({
    required BuildContext context,
    required dynamic user,
    required FirebaseAuthService authService,
    required VoidCallback onClose,
    required Function(String threadId, List<Map<String, String>> messages) onThreadSelected,
  }) {
    developer.log('🚀 Building profile sidebar', name: _logTag);
    developer.log('👤 User info: ${user?.email ?? "No email"}, ${user?.displayName ?? "No name"}', name: _logTag);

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
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("NEXUS AI", style: TextStyle(color: darkText, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                  IconButton(
                    onPressed: () {
                      developer.log('❌ Closing sidebar', name: _logTag);
                      onClose();
                    },
                    icon: const Icon(Icons.keyboard_backspace_rounded, color: darkText),
                  ),
                ],
              ),
            ),

            // PRIMARY ACTION: RESUME ANALYSIS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: InkWell(
                onTap: () {
                  developer.log('📄 Navigate to Resume Analysis Screen', name: _logTag);
                  onClose();
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeAnalysisScreen()));
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: darkText,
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

            // CHAT HISTORY
            Expanded(
              child: _buildCharmingHistory(
                user,
                context,
                onClose,
                onThreadSelected,
              ),
            ),

            // FOOTER
            _buildPerfectionistFooter(context, user, authService),
          ],
        ),
      ),
    );
  }

  // ================================
  // Chat History Widget
  // ================================
  static Widget _buildCharmingHistory(
      dynamic user,
      BuildContext context,
      VoidCallback onClose,
      Function(String threadId, List<Map<String, String>> messages) onThreadSelected,
      ) {
    developer.log('📜 Building chat history widget', name: _logTag);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchThreads(user?.email),
      builder: (context, snapshot) {
        developer.log('🔄 FutureBuilder state: ${snapshot.connectionState}', name: _logTag);

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF7C4DFF),
              strokeWidth: 2,
            ),
          );
        }

        if (snapshot.hasError) {
          developer.log('❌ Error loading threads: ${snapshot.error}', name: _logTag);
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                "Failed to load chats",
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ),
          );
        }

        final threads = snapshot.data ?? [];
        if (threads.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                "No recent chats",
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 15),
          itemCount: threads.length,
          itemBuilder: (context, index) {
            final thread = threads[index];
            final title = thread['title'] ?? 'Untitled Chat';
            final threadId = thread['id'] ?? 'no-id';

            return ListTile(
              dense: true,
              leading: const Icon(Icons.notes_rounded, size: 18, color: Colors.black38),
              title: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF2D3142),
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () async {
                developer.log('👆 Thread tapped: $title (ID: $threadId)', name: _logTag);

                // Show loading indicator
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(color: Color(0xFF7C4DFF)),
                  ),
                );

                try {
                  // Fetch chat history
                  final messages = await _fetchChatHistory(threadId, user?.email);

                  // Close loading dialog
                  if (context.mounted) Navigator.pop(context);

                  // Close sidebar
                  onClose();

                  // CRITICAL: Pass BOTH thread ID and messages to chat screen
                  // This ensures the chat screen knows which thread to continue
                  onThreadSelected(threadId, messages);

                  developer.log('✅ Loaded ${messages.length} messages for thread: $threadId', name: _logTag);
                } catch (e) {
                  developer.log('❌ Error loading chat history: $e', name: _logTag);

                  // Close loading dialog
                  if (context.mounted) Navigator.pop(context);

                  // Show error message
                  Fluttertoast.showToast(
                    msg: "Failed to load chat history",
                    backgroundColor: Colors.redAccent,
                    textColor: Colors.white,
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  // ================================
  // Fetch Threads from API
  // ================================
  static Future<List<Map<String, dynamic>>> _fetchThreads(String? email) async {
    try {
      if (email == null || email.isEmpty) {
        developer.log('⚠️ No email provided', name: _logTag);
        return [];
      }

      developer.log('📧 Using email: $email', name: _logTag);

      final url = Uri.parse('https://testing-dqmd.onrender.com/api/chat/threads')
          .replace(queryParameters: {'email': email});

      developer.log('🔗 Fetching threads from: $url', name: _logTag);

      final response = await http.get(
        url,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      developer.log('📥 Response status: ${response.statusCode}', name: _logTag);
      developer.log('📥 Response body: ${response.body}', name: _logTag);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        developer.log('📦 Decoded data type: ${data.runtimeType}', name: _logTag);
        developer.log('📦 Decoded data: $data', name: _logTag);

        if (data is Map<String, dynamic>) {
          if (data.containsKey('thread_ids') && data['thread_ids'] is List) {
            final threadList = data['thread_ids'] as List;
            developer.log('✅ Found ${threadList.length} threads', name: _logTag);

            return threadList.map((thread) {
              if (thread is Map<String, dynamic>) {
                return thread;
              } else if (thread is String) {
                return {'id': thread, 'title': 'Chat $thread'};
              }
              return {'id': 'unknown', 'title': 'Unknown Chat'};
            }).toList();
          }

          if (data.containsKey('threads') && data['threads'] is List) {
            final threadList = data['threads'] as List;
            return List<Map<String, dynamic>>.from(
                threadList.map((e) => e is Map<String, dynamic> ? e : {})
            );
          }
        } else if (data is List) {
          return List<Map<String, dynamic>>.from(
              data.map((e) => e is Map<String, dynamic> ? e : {})
          );
        }

        developer.log('⚠️ Unexpected response structure', name: _logTag);
        return [];
      } else {
        developer.log('❌ API error: ${response.statusCode} - ${response.body}', name: _logTag);
        return [];
      }
    } catch (e, stackTrace) {
      developer.log(
        '❌ Error fetching threads: $e',
        name: _logTag,
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  // ================================
  // Fetch Chat History from API
  // ================================
  static Future<List<Map<String, String>>> _fetchChatHistory(String threadId, String? email) async {
    try {
      if (email == null || email.isEmpty) {
        developer.log('⚠️ No email provided for chat history', name: _logTag);
        throw Exception('Email is required');
      }

      final url = Uri.parse('https://testing-dqmd.onrender.com/api/chat/history/$threadId')
          .replace(queryParameters: {'email': email});

      developer.log('🔗 Fetching chat history from: $url', name: _logTag);

      final response = await http.get(
        url,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      developer.log('📥 Chat history response status: ${response.statusCode}', name: _logTag);
      developer.log('📥 Chat history response body: ${response.body}', name: _logTag);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is Map<String, dynamic> && data.containsKey('messages')) {
          final messagesList = data['messages'] as List;

          List<Map<String, String>> formattedMessages = [];

          for (var message in messagesList) {
            if (message is Map<String, dynamic>) {
              // Add human message
              if (message.containsKey('Human')) {
                formattedMessages.add({
                  'role': 'user',
                  'content': message['Human'].toString(),
                });
              }

              // Add assistant message
              if (message.containsKey('Assistant')) {
                formattedMessages.add({
                  'role': 'assistant',
                  'content': message['Assistant'].toString(),
                });
              }
            }
          }

          developer.log('✅ Formatted ${formattedMessages.length} messages', name: _logTag);
          return formattedMessages;
        }

        developer.log('⚠️ Unexpected chat history response structure', name: _logTag);
        return [];
      } else {
        developer.log('❌ Chat history API error: ${response.statusCode}', name: _logTag);
        throw Exception('Failed to load chat history: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      developer.log(
        '❌ Error fetching chat history: $e',
        name: _logTag,
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // ================================
  // Footer
  // ================================
  static Widget _buildPerfectionistFooter(BuildContext context, dynamic user, FirebaseAuthService authService) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1)))),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                developer.log('⚙️ Edit Profile tapped', name: _logTag);
                _showComingSoon("Edit Profile");
              },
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
            onPressed: () {
              developer.log('🔐 Sign out button pressed', name: _logTag);
              _handleSignOut(context, authService);
            },
            icon: const Icon(Icons.power_settings_new_rounded, color: Colors.redAccent, size: 22),
          ),
        ],
      ),
    );
  }

  static void _showComingSoon(String feature) {
    developer.log('💬 Showing coming soon toast: $feature', name: _logTag);
    Fluttertoast.showToast(msg: "$feature coming soon!", backgroundColor: const Color(0xFF2D3142), textColor: Colors.white);
  }

  static Future<void> _handleSignOut(BuildContext context, FirebaseAuthService authService) async {
    developer.log('🚪 Sign out initiated', name: _logTag);

    final bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text("SIGN OUT", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
        content: const Text("Confirm logout from Nexus AI?"),
        actions: [
          TextButton(
            onPressed: () {
              developer.log('❌ Sign out cancelled', name: _logTag);
              Navigator.pop(context, false);
            },
            child: const Text("CANCEL", style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          TextButton(
            onPressed: () {
              developer.log('✅ Sign out confirmed', name: _logTag);
              Navigator.pop(context, true);
            },
            child: const Text("LOGOUT", style: TextStyle(color: Colors.redAccent, fontSize: 12)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      developer.log('🔄 Performing sign out...', name: _logTag);
      await authService.signOut();
      developer.log('✅ Sign out complete, navigating to login', name: _logTag);
      if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
    } else {
      developer.log('ℹ️ Sign out was not confirmed', name: _logTag);
    }
  }
}