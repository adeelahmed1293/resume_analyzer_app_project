import 'package:flutter/material.dart';
import '../services/firebase_auth_service.dart';
import '../models/chat_message.dart';
import '../widgets/chat_widgets.dart';
import '../widgets/profile_widgets.dart';
import '../utils/ai_response_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _showProfile = false;

  @override
  void initState() {
    super.initState();
    _startNewChat();
  }

  void _startNewChat() {
    setState(() {
      _messages.clear();
      _messages.add(ChatMessage(
        text: "Hello! I'm your AI assistant. How can I help you today?",
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });

    _messageController.clear();
    _scrollToBottom();

    // Simulate AI response
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _messages.add(ChatMessage(
          text: AIResponseHelper.getAIResponse(text),
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseAuthService authService = FirebaseAuthService();
    final user = authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Color(0xFF2D3142), size: 28),
          onPressed: () => setState(() => _showProfile = !_showProfile),
        ),
        title: const Text(
          'Nexus AI',
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF7C4DFF), size: 28),
            onPressed: _startNewChat,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Chat messages
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    child: _messages.isEmpty
                        ? ChatWidgets.buildEmptyState()
                        : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return ChatWidgets.buildMessageBubble(_messages[index]);
                      },
                    ),
                  ),
                ),
              ),

              // Contextual Suggestions (Quick Start)
              if (_messages.length <= 1)
                Container(
                  color: Colors.white,
                  child: ChatWidgets.buildSuggestions(_sendMessage),
                ),

              // FIXED: Input Area with SafeArea to avoid system navigation bars
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    // Reduced vertical padding to 4 and added a tiny bottom gap
                    padding: const EdgeInsets.only(top: 4, bottom: 12),
                    child: ChatWidgets.buildInputArea(
                      controller: _messageController,
                      onSendMessage: _sendMessage,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Profile / History Drawer Overlay
          if (_showProfile) ...[
            GestureDetector(
              onTap: () => setState(() => _showProfile = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                color: Colors.black.withOpacity(0.4),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.8,
                child: ProfileWidgets.buildProfileSidebar(
                  context: context,
                  user: user,
                  authService: authService,
                  onClose: () => setState(() => _showProfile = false),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}