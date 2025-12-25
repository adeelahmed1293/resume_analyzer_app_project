class AIResponseHelper {
  static String getAIResponse(String userMessage) {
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
}