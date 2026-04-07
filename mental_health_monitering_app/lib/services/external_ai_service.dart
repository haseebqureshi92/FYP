import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';

class ExternalAIService {
  static const String _openAiBaseUrl = 'https://api.openai.com/v1';
  static const String _geminiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta/models';

  // Method to send message to OpenAI
  static Future<String> sendMessageToOpenAI(String message, List<Map<String, String>> conversationHistory) async {
    try {
      const apiKey = ApiKeys.openAiKey;
      
      // Don't proceed if using the placeholder key
      if (apiKey == 'YOUR_OPENAI_API_KEY_HERE' || apiKey.contains('YOUR_')) {
        return _getFallbackResponse(message);
      }

      // Prepare the messages array with conversation history
      final messages = [
        {
          'role': 'system',
          'content': 'You are a professional mental health assistant. Provide empathetic, supportive, and evidence-based responses. '
                    'Focus on active listening, validation, and offering practical coping strategies. '
                    'If the user expresses suicidal ideation, provide crisis resources. '
                    'Maintain a professional yet warm tone throughout the conversation.'
        },
        ...conversationHistory.map((msg) => {'role': msg['role']!, 'content': msg['content']!}),
        {'role': 'user', 'content': message}
      ];

      final requestBody = jsonEncode({
        'model': ApiKeys.openAiModel,
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 500,
        'top_p': 1.0,
        'frequency_penalty': 0.0,
        'presence_penalty': 0.0,
      });

      final response = await http.post(
        Uri.parse('$_openAiBaseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final aiResponse = responseData['choices'][0]['message']['content'].toString().trim();
        return aiResponse;
      } else {
        return _getFallbackResponse(message);
      }
    } catch (e) {
      return _getFallbackResponse(message);
    }
  }

  // Method to send message to Google Gemini
  static Future<String> sendMessageToGemini(String message, List<Map<String, String>> conversationHistory) async {
    try {
      const apiKey = ApiKeys.geminiKey;
      
      // Don't proceed if using the placeholder key
      if (apiKey == 'YOUR_GEMINI_API_KEY_HERE' || apiKey.contains('YOUR_')) {
        return _getFallbackResponse(message);
      }

      // Prepare the prompt with conversation context
      String fullPrompt = 'You are a professional mental health assistant. Provide empathetic, supportive, and evidence-based responses. '
                        'Focus on active listening, validation, and offering practical coping strategies. '
                        'If the user expresses suicidal ideation, provide crisis resources. '
                        'Maintain a professional yet warm tone throughout the conversation.\n\n';

      // Add conversation history
      for (var msg in conversationHistory) {
        fullPrompt += '${msg['role'] == 'user' ? 'User:' : 'Assistant:'} ${msg['content']}\n';
      }
      
      // Add current message
      fullPrompt += 'User: $message\nAssistant:';

      final requestBody = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': fullPrompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 500,
          'topP': 0.9,
          'topK': 1
        }
      });

      final response = await http.post(
        Uri.parse('$_geminiBaseUrl/gemini-1.5-flash:generateContent?key=$apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final aiResponse = responseData['candidates'][0]['content']['parts'][0]['text'].toString().trim();
        return aiResponse;
      } else {
        return _getFallbackResponse(message);
      }
    } catch (e) {
      return _getFallbackResponse(message);
    }
  }

  // Fallback response when external APIs are not available
  static String _getFallbackResponse(String message) {
    // This provides a more dynamic fallback based on the user's input
    final lowerMessage = message.toLowerCase();
    
    // Crisis detection
    if (lowerMessage.contains('suicide') || lowerMessage.contains('kill myself') || 
        lowerMessage.contains('end it all') || lowerMessage.contains('die') ||
        lowerMessage.contains('want to die') || lowerMessage.contains('no reason to live') ||
        lowerMessage.contains('self harm') || lowerMessage.contains('cut myself') ||
        lowerMessage.contains('hurt myself') || lowerMessage.contains('not worth it') ||
        lowerMessage.contains('hopeless')) {
      return "🚨 CRISIS SITUATION DETECTED 🚨\n\n"
          "I'm very concerned about what you've shared. Please reach out for immediate help:\n\n"
          "🏥 National Suicide Prevention Lifeline: 988\n"
          "📱 Crisis Text Line: Text HOME to 741741\n"
          "📞 Emergency Services: 911 (US) or your local emergency number\n\n"
          "For Pakistan:\n"
          "📞 Rozan Mental Health Helpline: 0304-846-0444\n"
          "You matter, and there are people who want to help you. Please reach out now.";
    }
    
    // Mood-specific responses
    if (lowerMessage.contains('sad') || lowerMessage.contains('depressed') || lowerMessage.contains('down')) {
      return "I hear that you're feeling down, and I want you to know that it's okay to feel this way. "
          "Difficult emotions are a normal part of the human experience. What's been on your mind lately? "
          "Sometimes talking about our feelings can help lighten the load a little.";
    }
    
    if (lowerMessage.contains('anxious') || lowerMessage.contains('worry') || lowerMessage.contains('stressed')) {
      return "I understand you're feeling anxious or stressed. That can be really overwhelming. "
          "Let's try something simple together: take a deep breath in for 4 counts, hold for 4, and out for 6. "
          "This can help activate your body's relaxation response. What's been contributing to these feelings?";
    }
    
    if (lowerMessage.contains('happy') || lowerMessage.contains('good') || lowerMessage.contains('great')) {
      return "It's wonderful to hear you're feeling positive! What contributed to this good feeling? "
          "Recognizing what brings us joy can help us cultivate more of those moments in our lives.";
    }
    
    // Default empathetic response
    return "Thank you for sharing that with me. I'm here to listen and support you on your mental health journey. "
        "How are you feeling today, and is there anything specific you'd like to talk about or explore?";
  }

  // Method to determine which provider to use based on availability
  static Future<String> sendMessage(String message, List<Map<String, String>> conversationHistory) async {
    // Randomly select which provider to use to create more varied responses
    final providers = <Future<String> Function()>[];
    
    // Add OpenAI if key is available
    if (ApiKeys.openAiKey != 'YOUR_OPENAI_API_KEY_HERE' && 
        !ApiKeys.openAiKey.contains('YOUR_')) {
      providers.add(() => sendMessageToOpenAI(message, conversationHistory));
    }
    
    // Add Gemini if key is available
    if (ApiKeys.geminiKey != 'YOUR_GEMINI_API_KEY_HERE' && 
        !ApiKeys.geminiKey.contains('YOUR_')) {
      providers.add(() => sendMessageToGemini(message, conversationHistory));
    }
    
    if (providers.isEmpty) {
      // If no external keys are configured, return a more varied fallback response
      return _getMoreVariedFallbackResponse(message);
    }
    
    // Randomly select a provider to get varied responses
    final random = Random();
    final selectedProvider = providers[random.nextInt(providers.length)];
    
    try {
      return await selectedProvider();
    } catch (e) {
      // If the selected provider fails, try another one
      for (var provider in providers) {
        try {
          return await provider();
        } catch (e) {
          continue; // Try next provider
        }
      }
      // If all providers fail, return varied fallback
      return _getMoreVariedFallbackResponse(message);
    }
  }
  
  // Enhanced fallback response with more variety
  static String _getMoreVariedFallbackResponse(String message) {
    final lowerMessage = message.toLowerCase();
    
    // Crisis detection
    if (lowerMessage.contains('suicide') || lowerMessage.contains('kill myself') || 
        lowerMessage.contains('end it all') || lowerMessage.contains('die') ||
        lowerMessage.contains('want to die') || lowerMessage.contains('no reason to live') ||
        lowerMessage.contains('self harm') || lowerMessage.contains('cut myself') ||
        lowerMessage.contains('hurt myself') || lowerMessage.contains('not worth it') ||
        lowerMessage.contains('hopeless')) {
      return "🚨 CRISIS SITUATION DETECTED 🚨\n\n"
          "I'm very concerned about what you've shared. Please reach out for immediate help:\n\n"
          "🏥 National Suicide Prevention Lifeline: 988\n"
          "📱 Crisis Text Line: Text HOME to 741741\n"
          "📞 Emergency Services: 911 (US) or your local emergency number\n\n"
          "For Pakistan:\n"
          "📞 Rozan Mental Health Helpline: 0304-846-0444\n"
          "You matter, and there are people who want to help you. Please reach out now.";
    }
    
    // Create more varied responses based on mood and content
    final responses = <String>[];
    
    if (lowerMessage.contains('sad') || lowerMessage.contains('depressed') || lowerMessage.contains('down')) {
      responses.addAll([
        "I hear that you're feeling down, and I want you to know that it's okay to feel this way. "
        "Difficult emotions are a normal part of the human experience. What's been on your mind lately? "
        "Sometimes talking about our feelings can help lighten the load a little.",
        
        "It's completely understandable to feel this way sometimes. Remember that emotions are temporary, "
        "and you've gotten through difficult times before. Would you like to share what's contributing "
        "to these feelings?",
        
        "I'm here to listen without judgment. Your feelings are valid, and it takes courage to express them. "
        "Is there anything specific that's been weighing on you today?"
      ]);
    } else if (lowerMessage.contains('anxious') || lowerMessage.contains('worry') || lowerMessage.contains('stressed')) {
      responses.addAll([
        "I understand you're feeling anxious or stressed. That can be really overwhelming. "
        "Let's try something simple together: take a deep breath in for 4 counts, hold for 4, and out for 6. "
        "This can help activate your body's relaxation response. What's been contributing to these feelings?",
        
        "Anxiety can feel so intense, but remember that these feelings will pass. Your nervous system "
        "will calm down with time. Would you like to try a grounding technique together?",
        
        "It sounds like you're carrying a lot right now. Stress and anxiety are common responses "
        "to life's challenges. What would feel most supportive for you at this moment?"
      ]);
    } else if (lowerMessage.contains('happy') || lowerMessage.contains('good') || lowerMessage.contains('great')) {
      responses.addAll([
        "It's wonderful to hear you're feeling positive! What contributed to this good feeling? "
        "Recognizing what brings us joy can help us cultivate more of those moments in our lives.",
        
        "That's fantastic to hear! Positive emotions are so important for your wellbeing. "
        "What made this day or moment special for you?",
        
        "I love hearing that you're in a good place! These moments of positivity are valuable. "
        "What would you like to do to maintain this positive energy?"
      ]);
    } else {
      // General varied responses
      responses.addAll([
        "Thank you for sharing that with me. I'm here to listen and support you on your mental health journey. "
        "How are you feeling today, and is there anything specific you'd like to talk about or explore?",
        
        "I appreciate you reaching out and sharing your thoughts. What's most important to you right now? "
        "How can I best support you during this time?",
        
        "Your mental wellness matters, and I'm glad you're taking time to focus on it. "
        "What would be most helpful for you today?"
      ]);
    }
    
    // Randomly select a response from the available options
    final random = Random();
    return responses[random.nextInt(responses.length)];
  }
}