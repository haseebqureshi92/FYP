import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/api_keys.dart';
// Conversation context manager preserved for future enhancement
// import './conversation_context_manager.dart';

class GeminiMentalHealthChatbot {
  static final GeminiMentalHealthChatbot _instance = GeminiMentalHealthChatbot._internal();
  factory GeminiMentalHealthChatbot() => _instance;
  GeminiMentalHealthChatbot._internal();

  // Gemini API configuration
  static const String _apiKey = ApiKeys.geminiKey; // Use API key from config
  static const String _apiUrlBase = 'https://generativelanguage.googleapis.com/v1/';
    static String get _apiUrl => '$_apiUrlBase${ApiKeys.geminiModel}:generateContent';
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mental health focused prompts and context
  final List<String> _mentalHealthPrompts = [
    "You are a compassionate mental health support AI. Provide empathetic, non-judgmental responses.",
    "Focus on active listening and validation of feelings.",
    "Suggest healthy coping strategies and professional resources when appropriate.",
    "Never provide medical diagnosis - always recommend consulting healthcare professionals.",
    "Maintain professional boundaries while being supportive.",
  ];

  // Generate mental health focused response using Gemini
  Future<String> generateMentalHealthResponse(String userMessage, String userId) async {
    try {
      // Add mental health context to the prompt
      final fullPrompt = '''
${_mentalHealthPrompts.join('\n')}

User Message: "$userMessage"

Please provide a supportive, empathetic response focusing on mental wellness. 
Consider suggesting:
- Active listening and validation
- Healthy coping strategies
- Professional help resources when needed
- Self-care recommendations

Response:
''';

      // Prepare Gemini API request
      final requestBody = {
        'contents': [
          {
            'parts': [
              {'text': fullPrompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'topK': 40,
          'topP': 0.95,
          'maxOutputTokens': 1024,
        },
        'safetySettings': [
          {
            'category': 'HARM_CATEGORY_HARASSMENT',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
          {
            'category': 'HARM_CATEGORY_HATE_SPEECH',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
          {
            'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
          {
            'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          }
        ]
      };

      // Make API call to Gemini
      final response = await http.post(
        Uri.parse('$_apiUrl?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Extract response text
        final candidates = responseData['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'] as Map?;
          final parts = content?['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            final responseText = parts[0]['text'] as String?;
            
            if (responseText != null) {
              // Log conversation for user history
              await _logConversation(userId, userMessage, responseText);
              
              // Add mental health resources footer
              final enhancedResponse = _addMentalHealthResources(responseText);
              return enhancedResponse;
            }
          }
        }
      }

      // Fallback to default response if API fails
      return _getDefaultMentalHealthResponse(userMessage);

    } catch (e) {
      // Log error and return fallback response
      return _getDefaultMentalHealthResponse(userMessage);
    }
  }

  // Log conversation to Firestore
  Future<void> _logConversation(String userId, String userMessage, String botResponse) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('chat_history')
          .add({
        'user_message': userMessage,
        'bot_response': botResponse,
        'timestamp': FieldValue.serverTimestamp(),
        'model': 'gemini-mental-health',
      });
    } catch (e) {
      // Silently handle logging errors
    }
  }

  // Add mental health resources to responses
  String _addMentalHealthResources(String response) {
    final crisisKeywords = ['suicide', 'kill myself', 'end my life', 'hurt myself', 'crisis'];
    final sadKeywords = ['depressed', 'sad', 'hopeless', 'worthless', 'anxious'];
    
    if (crisisKeywords.any((keyword) => response.toLowerCase().contains(keyword))) {
      return '$response\n\n🚨 **Crisis Resources:**\n'
          '- National Suicide Prevention Lifeline: 988\n'
          '- Crisis Text Line: Text HOME to 741741\n'
          '- Emergency Services: 911\n'
          '\nPlease reach out for immediate support.';
    }
    
    if (sadKeywords.any((keyword) => response.toLowerCase().contains(keyword))) {
      return '$response\n\n💙 **Support Resources:**\n'
          '- SAMHSA National Helpline: 1-800-662-4357\n'
          '- NAMI Helpline: 1-800-950-6264\n'
          '- Consider reaching out to a mental health professional';
    }
    
    return response;
  }

  // Default mental health responses when API is unavailable
  String _getDefaultMentalHealthResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();
    
    if (lowerMessage.contains('stress') || lowerMessage.contains('anxious')) {
      return "I understand you're feeling stressed or anxious right now. "
          "Here are some grounding techniques that might help:\n\n"
          "• Take 5 slow, deep breaths\n"
          "• Focus on 5 things you can see, 4 you can touch, 3 you can hear\n"
          "• Try progressive muscle relaxation\n"
          "• Consider talking to someone you trust\n\n"
          "Remember, these feelings are temporary and you're not alone.";
    }
    
    if (lowerMessage.contains('sad') || lowerMessage.contains('depressed')) {
      return "I hear that you're going through a difficult time. "
          "Your feelings are valid and important.\n\n"
          "Some gentle suggestions:\n"
          "• Reach out to a trusted friend or family member\n"
          "• Try to maintain basic self-care routines\n"
          "• Consider professional counseling support\n"
          "• Small steps forward still count as progress\n\n"
          "You deserve care and support during this time.";
    }
    
    if (lowerMessage.contains('sleep')) {
      return "Sleep difficulties can significantly impact mental wellness. "
          "Here are some sleep hygiene tips:\n\n"
          "• Keep a consistent sleep schedule\n"
          "• Create a relaxing bedtime routine\n"
          "• Limit screen time before bed\n"
          "• Keep your bedroom cool and comfortable\n"
          "• Avoid caffeine late in the day\n\n"
          "If sleep problems persist, consider consulting a healthcare provider.";
    }
    
    // General supportive response
    return "Thank you for sharing that with me. I'm here to listen and support you. "
        "While I can offer general wellness suggestions, I encourage you to:\n\n"
        "• Connect with trusted friends or family\n"
        "• Maintain healthy routines when possible\n"
        "• Consider professional mental health support\n"
        "• Practice self-compassion during difficult times\n\n"
        "Your mental wellness matters, and support is available.";
  }

  // Get conversation history for a user
  Future<List<Map<String, dynamic>>> getConversationHistory(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('chat_history')
          .orderBy('timestamp', descending: true)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'user_message': data['user_message'],
          'bot_response': data['bot_response'],
          'timestamp': data['timestamp'],
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Clear conversation history
  Future<void> clearConversationHistory(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('chat_history')
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      // Silently handle errors
    }
  }

  // Check if API key is configured
  bool isApiKeyConfigured() {
    return _apiKey != 'YOUR_GEMINI_API_KEY_HERE' && _apiKey.isNotEmpty && _apiKey != const String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'YOUR_GEMINI_API_KEY_HERE');
  }

  // Get mental health tips and resources
  List<Map<String, dynamic>> getMentalHealthTips() {
    return [
      {
        'title': 'Daily Mindfulness',
        'tip': 'Practice 5 minutes of mindful breathing each day',
        'category': 'stress_management'
      },
      {
        'title': 'Social Connection',
        'tip': 'Reach out to one person you trust each day',
        'category': 'social_support'
      },
      {
        'title': 'Physical Activity',
        'tip': 'Take a 10-minute walk outdoors when possible',
        'category': 'physical_wellness'
      },
      {
        'title': 'Sleep Hygiene',
        'tip': 'Maintain consistent sleep and wake times',
        'category': 'sleep_health'
      },
      {
        'title': 'Professional Help',
        'tip': 'Consider therapy or counseling when needed',
        'category': 'professional_support'
      },
    ];
  }
}