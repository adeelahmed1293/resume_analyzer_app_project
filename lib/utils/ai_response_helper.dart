import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class AIResponseHelper {
  static const String _baseUrl = 'https://testing-dqmd.onrender.com/api';
  static const Uuid _uuid = Uuid();

  // Store the current thread ID for the conversation
  static String? _currentThreadId;

  /// Generate a new random thread ID
  static String generateThreadId() {
    _currentThreadId = _uuid.v4();
    return _currentThreadId!;
  }

  /// Get the current thread ID or generate a new one
  static String getCurrentThreadId() {
    _currentThreadId ??= generateThreadId();
    return _currentThreadId!;
  }

  /// Reset the thread ID (for new chat)
  static void resetThreadId() {
    _currentThreadId = null;
  }

  /// Send a chat message to the API and get AI response
  static Future<String> getAIResponse({
    required String userMessage,
    required String userEmail,
    String? threadId,
  }) async {
    try {
      // Use provided threadId or get/generate current one
      final String activeThreadId = threadId ?? getCurrentThreadId();

      // Prepare the request body
      final Map<String, dynamic> requestBody = {
        'message': userMessage,
        'email': userEmail,
        'thread_id': activeThreadId,
      };

      print('Sending request to API:');
      print('URL: $_baseUrl/chat');
      print('Body: ${jsonEncode(requestBody)}');

      // Make the POST request
      final response = await http.post(
        Uri.parse('$_baseUrl/chat'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      // Check if the request was successful
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // Extract the AI response from the response data
        // Adjust these keys based on your actual API response structure
        if (responseData.containsKey('response')) {
          return responseData['response'] as String;
        } else if (responseData.containsKey('message')) {
          return responseData['message'] as String;
        } else if (responseData.containsKey('content')) {
          return responseData['content'] as String;
        } else {
          // If we can't find a standard key, return the whole response as a string
          return responseData.toString();
        }
      } else {
        // Handle error responses
        print('Error: ${response.statusCode} - ${response.body}');
        return _getErrorMessage(response.statusCode);
      }
    } catch (e) {
      print('Exception in getAIResponse: $e');
      return _getExceptionMessage(e);
    }
  }

  /// Get appropriate error message based on status code
  static String _getErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return "Sorry, there was an issue with your request. Please try again.";
      case 401:
        return "Authentication failed. Please check your credentials.";
      case 403:
        return "Access denied. You don't have permission for this action.";
      case 404:
        return "Service not found. Please check your connection.";
      case 500:
        return "Server error. Please try again later.";
      case 503:
        return "Service temporarily unavailable. Please try again later.";
      default:
        return "An unexpected error occurred (Code: $statusCode). Please try again.";
    }
  }

  /// Get appropriate message for exceptions
  static String _getExceptionMessage(dynamic error) {
    if (error.toString().contains('SocketException') ||
        error.toString().contains('NetworkException')) {
      return "No internet connection. Please check your network and try again.";
    } else if (error.toString().contains('TimeoutException')) {
      return "Request timed out. Please check your connection and try again.";
    } else if (error.toString().contains('FormatException')) {
      return "Invalid response from server. Please try again.";
    } else {
      return "Something went wrong. Please try again later.";
    }
  }

  /// Fallback method for offline/testing scenarios
  static String getOfflineResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();

    if (lowerMessage.contains('interview')) {
      return "I can help you prepare for interviews! Tell me about the position you're applying for.";
    } else if (lowerMessage.contains('resume')) {
      return "I'd be happy to help with your resume! Upload it and I'll analyze it for you.";
    } else if (lowerMessage.contains('flutter')) {
      return "Flutter is a great framework! What specific Flutter topic would you like to discuss?";
    } else if (lowerMessage.contains('tech lead') || lowerMessage.contains('role')) {
      return "For a Tech Lead role, focus on leadership skills, technical expertise, and team management experience.";
    } else {
      return "That's interesting! Could you provide more details so I can assist you better?";
    }
  }

  /// Check if we have an active thread
  static bool hasActiveThread() {
    return _currentThreadId != null;
  }

  /// Get the current thread ID without generating a new one
  static String? getThreadIdIfExists() {
    return _currentThreadId;
  }
}

/// Model classes for API communication
class ChatRequest {
  final String message;
  final String email;
  final String threadId;

  ChatRequest({
    required this.message,
    required this.email,
    required this.threadId,
  });

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'email': email,
      'thread_id': threadId,
    };
  }
}

class ChatResponse {
  final String response;
  final String threadId;
  final DateTime timestamp;

  ChatResponse({
    required this.response,
    required this.threadId,
    required this.timestamp,
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      response: json['response'] ?? json['message'] ?? '',
      threadId: json['thread_id'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }
}