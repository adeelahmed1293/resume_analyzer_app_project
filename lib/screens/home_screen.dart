import 'package:flutter/material.dart';
import '../services/firebase_auth_service.dart';
import '../models/chat_message.dart';
import '../widgets/chat_widgets.dart';
import '../widgets/profile_widgets.dart';
import '../utils/ai_response_helper.dart';
import 'dart:developer' as developer;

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
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startNewChat();
  }

  void _startNewChat() {
    setState(() {
      _messages.clear();
      // Reset thread ID for new chat
      AIResponseHelper.resetThreadId();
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

  // Handle thread selection from sidebar
  void _handleThreadSelected(String threadId, List<Map<String, String>> messages) {
    developer.log('🔄 Loading thread: $threadId with ${messages.length} messages');

    setState(() {
      _messages.clear();
      _messages.addAll(ChatWidgets.convertApiMessagesToChatMessages(messages));
    });

    // Auto-scroll to bottom after loading messages
    _scrollToBottom();
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message to UI
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      // Get user email from Firebase Auth
      final FirebaseAuthService authService = FirebaseAuthService();
      final user = authService.currentUser;
      final userEmail = user?.email ?? 'guest@example.com';

      developer.log('📤 Sending message to API...');
      developer.log('Thread ID: ${AIResponseHelper.getCurrentThreadId()}');
      developer.log('User Email: $userEmail');
      developer.log('Message: $text');

      // Get AI response from API
      final aiResponse = await AIResponseHelper.getAIResponse(
        userMessage: text,
        userEmail: userEmail,
      );

      developer.log('📥 Received AI response: ${aiResponse.substring(0, aiResponse.length > 100 ? 100 : aiResponse.length)}...');

      // Add AI response to UI
      setState(() {
        _messages.add(ChatMessage(
          text: aiResponse,
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      developer.log('❌ Error sending message: $e');

      // Show error message in chat
      setState(() {
        _messages.add(ChatMessage(
          text: "Sorry, I encountered an error. Please try again.",
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });

      _scrollToBottom();
    }
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              color: Color(0xFF00D9E1),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(22),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFF7C4DFF).withOpacity(0.6),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Thinking...',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
          'Resume Analyzer Pro',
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
                      itemCount: _messages.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        // Show loading indicator at the end
                        if (index == _messages.length && _isLoading) {
                          return _buildLoadingIndicator();
                        }
                        return ChatWidgets.buildMessageBubble(_messages[index]);
                      },
                    ),
                  ),
                ),
              ),

              // Contextual Suggestions (Quick Start)
              if (_messages.length <= 1 && !_isLoading)
                Container(
                  color: Colors.white,
                  child: ChatWidgets.buildSuggestions(_sendMessage),
                ),

              // Input Area with SafeArea to avoid system navigation bars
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
                  onThreadSelected: _handleThreadSelected,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}