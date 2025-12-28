import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/chat_message.dart';

class FormattedMessageWidget extends StatelessWidget {
  final ChatMessage message;

  const FormattedMessageWidget({
    Key? key,
    required this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isUser) ...[
            _buildAvatar(Icons.smart_toy_rounded),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Container(
              constraints: message.isUser
                  ? const BoxConstraints(maxWidth: 280)
                  : const BoxConstraints(maxWidth: 500),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: message.isUser
                    ? const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF6236FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                    : null,
                color: message.isUser ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(22),
                  topRight: const Radius.circular(22),
                  bottomLeft: Radius.circular(message.isUser ? 22 : 4),
                  bottomRight: Radius.circular(message.isUser ? 4 : 22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: message.isUser
                  ? _buildSimpleText(message.text, message.isUser)
                  : _buildFormattedContent(message.text),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 12),
            _buildAvatar(Icons.person_rounded, isUser: true),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar(IconData icon, {bool isUser = false}) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isUser ? Colors.white : const Color(0xFFF0F0F0),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Icon(
        icon,
        color: isUser ? const Color(0xFF7C4DFF) : const Color(0xFF00D9E1),
        size: 18,
      ),
    );
  }

  Widget _buildSimpleText(String text, bool isUser) {
    return Text(
      text,
      style: TextStyle(
        color: isUser ? Colors.white : const Color(0xFF2D3142),
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
    );
  }

  Widget _buildFormattedContent(String text) {
    final parts = _parseMessage(text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: parts.map((part) {
        if (part['type'] == 'code') {
          return _buildCodeBlock(part['content']!, part['language']);
        } else if (part['type'] == 'heading') {
          return _buildHeading(part['content']!);
        } else if (part['type'] == 'bold') {
          return _buildBoldText(part['content']!);
        } else {
          return _buildNormalText(part['content']!);
        }
      }).toList(),
    );
  }

  List<Map<String, String>> _parseMessage(String text) {
    final List<Map<String, String>> parts = [];
    final lines = text.split('\n');

    String currentBlock = '';
    String? currentLanguage;
    bool inCodeBlock = false;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      if (line.startsWith('```')) {
        if (inCodeBlock) {
          parts.add({
            'type': 'code',
            'content': currentBlock.trim(),
            'language': currentLanguage ?? 'text',
          });
          currentBlock = '';
          currentLanguage = null;
          inCodeBlock = false;
        } else {
          if (currentBlock.isNotEmpty) {
            parts.add({'type': 'text', 'content': currentBlock.trim()});
            currentBlock = '';
          }
          currentLanguage = line.substring(3).trim();
          inCodeBlock = true;
        }
        continue;
      }

      if (inCodeBlock) {
        currentBlock += line + '\n';
      } else {
        if (line.startsWith('##') && !line.startsWith('###')) {
          if (currentBlock.isNotEmpty) {
            parts.add({'type': 'text', 'content': currentBlock.trim()});
            currentBlock = '';
          }
          parts.add({
            'type': 'heading',
            'content': line.replaceFirst('##', '').trim(),
          });
        } else if (line.contains('**')) {
          if (currentBlock.isNotEmpty) {
            parts.add({'type': 'text', 'content': currentBlock.trim()});
            currentBlock = '';
          }
          parts.add({
            'type': 'bold',
            'content': line.replaceAll('**', ''),
          });
        } else {
          currentBlock += line + '\n';
        }
      }
    }

    if (currentBlock.isNotEmpty) {
      parts.add({
        'type': inCodeBlock ? 'code' : 'text',
        'content': currentBlock.trim(),
        'language': currentLanguage ?? 'text',
      });
    }

    return parts;
  }

  Widget _buildCodeBlock(String code, String? language) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      constraints: const BoxConstraints(maxWidth: double.infinity),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  language ?? 'code',
                  style: const TextStyle(
                    color: Color(0xFF00D9E1),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C4DFF).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy, color: Color(0xFF7C4DFF), size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Copy',
                          style: TextStyle(
                            color: Color(0xFF7C4DFF),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 400),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(
                    code,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: Color(0xFFE0E0E0),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF2D3142),
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
      ),
    );
  }

  Widget _buildBoldText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF2D3142),
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildNormalText(String text) {
    if (text.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF2D3142),
          fontSize: 15,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
      ),
    );
  }
}

class ChatWidgets {
  static Widget buildMessageBubble(ChatMessage message) {
    return FormattedMessageWidget(message: message);
  }

  static Widget buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D9E1), Color(0xFF7C4DFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7C4DFF).withOpacity(0.4),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 50),
          ),
          const SizedBox(height: 32),
          const Text(
            'Nexus AI',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D3142),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Your professional partner for Flutter development and career growth.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildSuggestions(void Function(String) onSuggestionTap) {
    final suggestions = [
      '🚀 Interview Questions',
      '📄 Resume Tips',
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline_rounded, size: 16, color: Color(0xFF7C4DFF)),
              const SizedBox(width: 8),
              Text(
                'QUICK START',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: suggestions.map((suggestion) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  onTap: () => onSuggestionTap(suggestion.substring(3)),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFF7C4DFF).withOpacity(0.1)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8),
                      ],
                    ),
                    child: Text(
                      suggestion,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF2D3142)),
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildInputArea({
    required TextEditingController controller,
    required Function(String) onSendMessage,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: controller,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  hintText: 'Ask Nexus AI...',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15, fontWeight: FontWeight.w400),
                  border: InputBorder.none,
                  prefixIcon: const Icon(Icons.grid_view_rounded, color: Colors.grey, size: 20),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
                onSubmitted: onSendMessage,
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => onSendMessage(controller.text),
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF00D9E1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C4DFF).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  static List<ChatMessage> convertApiMessagesToChatMessages(List<Map<String, String>> apiMessages) {
    return apiMessages.map((msg) {
      final role = msg['role'] ?? 'user';
      final content = msg['content'] ?? '';

      return ChatMessage(
        text: content,
        isUser: role == 'user',
        timestamp: DateTime.now(),
      );
    }).toList();
  }
}