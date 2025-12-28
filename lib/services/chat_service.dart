import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class ChatService {
  static const String baseUrl = 'https://testing-dqmd.onrender.com/api';
  static const uuid = Uuid();

  // Generate a random thread ID
  static String generateThreadId() {
    return uuid.v4();
  }

  // Send chat message to API
  static Future<Map<String, dynamic>> sendMessage({
    required String message,
    required String email,
    required String threadId,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/chat');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'message': message,
          'email': email,
          'thread_id': threadId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data,
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to send message. Status: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }

  // Parse API response to extract AI message
  static String extractAIResponse(Map<String, dynamic> apiResponse) {
    try {
      // Adjust these keys based on your actual API response structure
      if (apiResponse.containsKey('response')) {
        return apiResponse['response'] as String;
      } else if (apiResponse.containsKey('message')) {
        return apiResponse['message'] as String;
      } else if (apiResponse.containsKey('data')) {
        final data = apiResponse['data'];
        if (data is Map && data.containsKey('response')) {
          return data['response'] as String;
        }
      }
      return 'Sorry, I could not process the response.';
    } catch (e) {
      return 'Error parsing response: ${e.toString()}';
    }
  }
}