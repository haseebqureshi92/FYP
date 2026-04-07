// OpenAI Service for enhanced chatbot responses
// This service provides more sophisticated and natural conversational AI using OpenAI's GPT models

import 'dart:convert';
import 'dart:math';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';

class OpenAIService {
  static const String _apiUrl = 'https://api.openai.com/v1/chat/completions';
  
  // Conversation history to maintain context
  static final List<Map<String, dynamic>> _conversationHistory = [];
  
  // Add message to conversation history
  static void addMessageToHistory(String role, String content) {
    _conversationHistory.add({
      'role': role,
      'content': content,
    });
    
    // Keep only the last 10 messages to manage token usage
    if (_conversationHistory.length > 10) {
      _conversationHistory.removeAt(0);
    }
  }
  
  // Clear conversation history
  static void clearConversationHistory() {
    _conversationHistory.clear();
  }
  
  // Generate chatbot response using OpenAI GPT
  static Future<String> generateChatbotResponse(String userMessage) async {
    // Check if API key is configured
    if (ApiKeys.openAiKey == 'YOUR_OPENAI_API_KEY_HERE' || ApiKeys.openAiKey.isEmpty) {
      // Log API key issue for debugging purposes but avoid print in production
      return _getFallbackResponse();
    }
    
    try {
      // Add user message to history
      addMessageToHistory('user', userMessage);
      
      // Prepare messages for the API request
      final messages = [
        {
          'role': 'system',
          'content': 'You are a professional mental health assistant. Provide empathetic, supportive, and helpful responses. '
              'Ask follow-up questions when appropriate. If someone seems to be in crisis, encourage them to seek professional help immediately. '
              'Keep responses concise but meaningful. Always prioritize user safety and well-being. '
              'If the user mentions suicidal thoughts or self-harm, provide crisis resources and encourage immediate professional help. '
              'Respond in the same language the user is using (English or Urdu).',
        },
        ..._conversationHistory,
      ];
      
      // Prepare the request body with enhanced parameters
      final requestBody = {
        'model': ApiKeys.openAiModel,
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 500, // Increased token limit for more detailed responses
        'frequency_penalty': 0.5, // Reduce repetition
        'presence_penalty': 0.5, // Encourage new topics
      };
      
      // Make the API request with timeout
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${ApiKeys.openAiKey}',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30)); // 30-second timeout
      
      // Check if request was successful
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final aiResponse = responseData['choices'][0]['message']['content'].trim();
        
        // Add AI response to history
        addMessageToHistory('assistant', aiResponse);
        
        return aiResponse;
      } else if (response.statusCode == 401) {
        // Log authentication error for debugging purposes but avoid print in production
        return 'I\'m having trouble connecting to my AI brain right now. Please make sure the API key is properly configured.';
      } else if (response.statusCode == 429) {
        // Log rate limit error for debugging purposes but avoid print in production
        return 'I\'m a bit overwhelmed right now. Let\'s take a moment and try again in a few minutes.';
      } else if (response.statusCode >= 500) {
        // Log server error for debugging purposes but avoid print in production
        return 'My AI brain is taking a break right now. I\'ll be back soon to help you.';
      } else {
        // Log API error for debugging purposes but avoid print in production
        return _getFallbackResponse();
      }
    } on TimeoutException {
      // Log timeout error for debugging purposes but avoid print in production
      return 'I\'m taking a bit longer to think right now. Would you like to try again?';
    } catch (e) {
      // Log general error for debugging purposes but avoid print in production
      return _getFallbackResponse();
    }
  }
  
  // Fallback response when API is not available
  static String _getFallbackResponse() {
    final fallbackResponses = [
      "I understand you're sharing your thoughts with me. It's important to express your feelings.",
      "Thank you for telling me about this. Your feelings are valid and important.",
      "I'm here to listen. Would you like to share more about what you're experiencing?",
      "It sounds like you're going through something challenging right now. How can I support you?",
      "I appreciate you opening up. Sometimes talking about our feelings can be helpful.",
    ];
    
    // Return a random fallback response
    final random = Random();
    return fallbackResponses[random.nextInt(fallbackResponses.length)];
  }
}