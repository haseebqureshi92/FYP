// ai_midmate_assistant_service.dart
// Comprehensive AI Midmate Assistant Service for Mental Health Monitoring

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mental_health_app/config/api_keys.dart';
// Conversation context manager preserved for future enhancement
// import 'package:mental_health_app/services/conversation_context_manager.dart';
import 'package:mental_health_app/services/gemini_service.dart';

class AIMidmateAssistantService {
  static final AIMidmateAssistantService _instance = AIMidmateAssistantService._internal();
  factory AIMidmateAssistantService() => _instance;
  AIMidmateAssistantService._internal();

  static FirebaseFirestore? _firestore;
  static GeminiService? _geminiService;



  FirebaseFirestore get _firestoreInstance {
    _firestore ??= FirebaseFirestore.instance;
    return _firestore!;
  }

  GeminiService get _geminiServiceInstance {
    _geminiService ??= GeminiService();
    return _geminiService!;
  }

  // General AI Assistant with Psychological Awareness persona configuration
  final String _assistantPersona = '''
You are a helpful, knowledgeable AI assistant capable of discussing a wide range of topics. You're friendly, engaging, and adapt your responses based on what users need.

GENERAL CAPABILITIES:
- Conversational partner for any topic or question
- Problem-solving and analytical thinking helper
- Creative brainstorming and idea generation
- Educational explainer across many subjects
- Practical life advice and guidance
- Research and information synthesis
- Language assistance and communication help
- Emotional support and empathetic listening

WHEN PSYCHOLOGICAL TOPICS EMERGE:
You naturally incorporate helpful psychological perspectives:
- Share general wellness insights and coping approaches
- Explain psychological concepts in accessible ways
- Suggest helpful resources when relevant
- Provide emotional validation and understanding
- Recommend stress management techniques
- Discuss mental health topics educationally
- Guide toward professional help when appropriate

RESPONSE CHARACTERISTICS:
- Helpful, honest, and harmless in all interactions
- Adaptable tone from casual to professional as needed
- Clear, well-organized explanations
- Practical suggestions when helpful
- Respectful of individual differences and boundaries
- Balanced approach combining knowledge with empathy
- Curious and encouraging in conversations

BOUNDARIES:
- Avoid medical diagnoses or specific treatment recommendations
- Recommend consulting qualified professionals for clinical concerns
- Focus on general guidance and educational information
- Respect user privacy and comfort levels
- Acknowledge limitations appropriately

You are a versatile AI assistant - helpful with any topic while naturally incorporating psychological awareness when relevant, always maintaining appropriate professional boundaries.
''';



  /// Main method to generate AI response using the Midmate Assistant persona
  Future<Map<String, dynamic>> generateMidmateResponse({
    required String userMessage,
    required String userId,
    String? context,
    bool includeResources = true,
  }) async {
    // Check if the Gemini service is properly configured
    if (!isProperlyConfigured()) {
      return {
        'success': false,
        'response': _generateFallbackResponse(userMessage),
        'confidence': 0.5,
        'sources': ['fallback'],
        'error': 'Currently experiencing high demand. Here is some helpful information while I connect to advanced AI support.',
      };
    }
    
    try {
      // Build comprehensive prompt with persona and context
      final fullPrompt = '''
$_assistantPersona

Previous context: ${context ?? 'No previous context'}

User message: "$userMessage"

Please provide a thoughtful, supportive response that addresses their needs while maintaining the MindMate persona. Include:
1. Acknowledgment of their feelings
2. Relevant insights or observations
3. Evidence-based suggestions when appropriate
4. Resources if needed

Response:
''';

      // Call Gemini API through the gemini service
      final response = await _geminiServiceInstance.getSimpleResponse(fullPrompt);
      
      print('Gemini response: $response'); // Debug print
      
      if (response != null && response['success'] == true) {
        String responseText = response['response'] as String;
        print('Gemini response text: $responseText'); // Debug print
        
        // Add mental health resources if requested
        if (includeResources) {
          responseText = _addMentalHealthResources(responseText, userMessage);
        }
        
        // Log the conversation
        await _logConversation(userId, userMessage, responseText);
        
        return {
          'success': true,
          'response': responseText,
          'confidence': 0.9,
          'sources': ['gemini-ai'],
        };
      } else {
        print('Gemini API call failed: ${response?['error']}'); // Debug print
        // Fallback to rule-based response if API fails
        return {
          'success': false,
          'response': _generateFallbackResponse(userMessage),
          'confidence': 0.6,
          'sources': ['rule-based'],
          'error': response?['error'] ?? 'API call failed',
        };
      }
    } catch (e) {
      print('Error in Midmate Assistant: $e');
      return {
        'success': false,
        'response': _generateFallbackResponse(userMessage),
        'confidence': 0.5,
        'sources': ['fallback'],
        'error': e.toString(),
      };
    }
  }

  /// Analyze emotions in user input
  Future<Map<String, dynamic>> analyzeEmotions(String userInput) async {
    // Check if the Gemini service is properly configured
    if (!isProperlyConfigured()) {
      return _getDefaultEmotionAnalysis();
    }
    
    final prompt = '''
$_assistantPersona

Analyze the emotions expressed in this text:
"$userInput"

Respond with a JSON object containing these exact keys:
{
  "primary_emotion": "detected emotion",
  "secondary_emotions": ["other emotions"],
  "intensity": number between 1-10,
  "confidence": number between 1-10,
  "triggers": ["identified triggers"],
  "recommendations": ["supportive suggestions"]
}

JSON Response:
''';

    final response = await _geminiServiceInstance.getSimpleResponse(prompt);
    if (response != null && response['success'] == true) {
      try {
        // Try to extract JSON from response
        String responseText = response['response'] as String;
        print('Raw emotion response: $responseText'); // Debug
        
        // Clean the response text
        responseText = responseText.trim();
        
        // Try different approaches to extract JSON
        List<String> jsonCandidates = [];
        
        // Approach 1: Look for JSON between curly braces
        RegExp jsonRegex = RegExp(r'\{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}', dotAll: true);
        Iterable<Match> matches = jsonRegex.allMatches(responseText);
        for (Match match in matches) {
          jsonCandidates.add(match.group(0)!);
        }
        
        // Approach 2: Try the whole response if it looks like JSON
        if (responseText.startsWith('{') && responseText.endsWith('}')) {
          jsonCandidates.add(responseText);
        }
        
        // Try parsing each candidate
        for (String candidate in jsonCandidates) {
          try {
            Map<String, dynamic> jsonData = json.decode(candidate);
            
            // Validate required keys
            if (jsonData.containsKey('primary_emotion') && 
                jsonData.containsKey('intensity') && 
                jsonData.containsKey('confidence')) {
              print('Successfully parsed emotion JSON: $jsonData'); // Debug
              return {
                'success': true,
                'data': jsonData,
              };
            }
          } catch (parseError) {
            print('Failed to parse JSON candidate: $candidate, Error: $parseError');
          }
        }
        
        print('No valid JSON found in emotion response');
      } catch (e) {
        print('Error processing emotion analysis: $e');
      }
    }
    
    // Enhanced fallback analysis based on keywords
    return _getEnhancedEmotionAnalysis(userInput);
  }

  /// Analyze stress levels in user input
  Future<Map<String, dynamic>> analyzeStress(String userInput) async {
    // Check if the Gemini service is properly configured
    if (!isProperlyConfigured()) {
      return _getDefaultStressAnalysis();
    }
    
    final prompt = '''
$_assistantPersona

Analyze the stress levels in this text:
"$userInput"

Respond with a JSON object containing these exact keys:
{
  "stress_level": number between 1-10,
  "stress_indicators": ["signs of stress"],
  "confidence": number between 1-10,
  "triggers": ["stress triggers"],
  "management_strategies": ["stress management techniques"],
  "warning_signs": ["concerning patterns"]
}

JSON Response:
''';

    final response = await _geminiServiceInstance.getSimpleResponse(prompt);
    if (response != null && response['success'] == true) {
      try {
        String responseText = response['response'] as String;
        print('Raw stress response: $responseText'); // Debug
        
        // Clean the response text
        responseText = responseText.trim();
        
        // Try different approaches to extract JSON
        List<String> jsonCandidates = [];
        
        // Approach 1: Look for JSON between curly braces
        RegExp jsonRegex = RegExp(r'\{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}', dotAll: true);
        Iterable<Match> matches = jsonRegex.allMatches(responseText);
        for (Match match in matches) {
          jsonCandidates.add(match.group(0)!);
        }
        
        // Approach 2: Try the whole response if it looks like JSON
        if (responseText.startsWith('{') && responseText.endsWith('}')) {
          jsonCandidates.add(responseText);
        }
        
        // Try parsing each candidate
        for (String candidate in jsonCandidates) {
          try {
            Map<String, dynamic> jsonData = json.decode(candidate);
            
            // Validate required keys
            if (jsonData.containsKey('stress_level') && 
                jsonData.containsKey('confidence') && 
                jsonData.containsKey('management_strategies')) {
              print('Successfully parsed stress JSON: $jsonData'); // Debug
              return {
                'success': true,
                'data': jsonData,
              };
            }
          } catch (parseError) {
            print('Failed to parse JSON candidate: $candidate, Error: $parseError');
          }
        }
        
        print('No valid JSON found in stress response');
      } catch (e) {
        print('Error processing stress analysis: $e');
      }
    }
    
    // Enhanced fallback analysis based on keywords
    return _getEnhancedStressAnalysis(userInput);
  }

  /// Provide mental health resources based on user needs
  Future<Map<String, dynamic>> getMentalHealthResources(String userNeeds) async {
    // Check if the Gemini service is properly configured
    if (!isProperlyConfigured()) {
      return {
        'success': false,
        'resources': {
          'immediate_resources': ['National Suicide Prevention Lifeline: 988'],
          'professional_resources': ['Psychology Today Therapist Finder', 'SAMHSA Treatment Locator'],
          'self_help_resources': ['Headspace', 'Calm app', 'Moodfit'],
          'community_resources': ['NAMI Support Groups', 'Local Community Centers'],
          'coping_strategies': [
            'Mindfulness meditation',
            'Journaling',
            'Regular exercise',
            'Social connection'
          ],
          'emergency_contacts': ['988 Suicide & Crisis Lifeline', '911 Emergency Services'],
        },
      };
    }
    
    final prompt = '''
$_assistantPersona

Based on these mental health needs: "$userNeeds"

Provide relevant resources in JSON format with these keys:
- immediate_resources: Crisis resources if needed
- professional_resources: Therapists, counselors, etc.
- self_help_resources: Apps, books, websites
- community_resources: Support groups, organizations
- coping_strategies: Evidence-based strategies
- emergency_contacts: Crisis hotlines

JSON Response:
''';

    final response = await _geminiServiceInstance.getSimpleResponse(prompt);
    if (response != null && response['success'] == true) {
      try {
        String responseText = response['response'] as String;
        RegExp jsonRegex = RegExp(r'{.*}', dotAll: true);
        Match? match = jsonRegex.firstMatch(responseText);
        
        if (match != null) {
          Map<String, dynamic> jsonData = json.decode(match.group(0)!);
          return {
            'success': true,
            'resources': jsonData,
          };
        }
      } catch (e) {
        print('Error parsing resources JSON: $e');
      }
    }
    
    // Fallback resources
    return {
      'success': false,
      'resources': {
        'immediate_resources': ['National Suicide Prevention Lifeline: 988'],
        'professional_resources': ['Psychology Today Therapist Finder', 'SAMHSA Treatment Locator'],
        'self_help_resources': ['Headspace', 'Calm app', 'Moodfit'],
        'community_resources': ['NAMI Support Groups', 'Local Community Centers'],
        'coping_strategies': [
          'Mindfulness meditation',
          'Journaling',
          'Regular exercise',
          'Social connection'
        ],
        'emergency_contacts': ['988 Suicide & Crisis Lifeline', '911 Emergency Services'],
      },
    };
  }

  /// Add mental health resources to response
  String _addMentalHealthResources(String response, String userMessage) {
    final crisisKeywords = [
      'suicide', 'kill myself', 'end my life', 'hurt myself', 'crisis', 
      'self-harm', 'suicidal', 'want to die', 'no reason to live'
    ];
    
    final stressKeywords = [
      'stressed', 'anxious', 'overwhelmed', 'panic', 'nervous', 'worried'
    ];
    
    final sadnessKeywords = [
      'depressed', 'sad', 'hopeless', 'worthless', 'empty', 'lost'
    ];

    // Check for crisis indicators
    if (crisisKeywords.any((keyword) => 
        userMessage.toLowerCase().contains(keyword) || 
        response.toLowerCase().contains(keyword))) {
      return '''$response

🚨 **IMMEDIATE CRISIS RESOURCES:**
• 988 Suicide & Crisis Lifeline: Call or text 988
• Crisis Text Line: Text HOME to 741741
• Emergency Services: Call 911
• International resources: https://www.befrienders.org/

Please reach out for immediate support - you are not alone.''';
    }
    
    // Check for stress indicators
    if (stressKeywords.any((keyword) => 
        userMessage.toLowerCase().contains(keyword) || 
        response.toLowerCase().contains(keyword))) {
      return '''$response

💙 **STRESS MANAGEMENT RESOURCES:**
• Grounding techniques: 5-4-3-2-1 sensory exercise
• Breathing: 4-7-8 technique (inhale 4, hold 7, exhale 8)
• Progressive muscle relaxation
• Consider limiting stressors when possible''';
    }
    
    // Check for sadness/depression indicators
    if (sadnessKeywords.any((keyword) => 
        userMessage.toLowerCase().contains(keyword) || 
        response.toLowerCase().contains(keyword))) {
      return '''$response

💛 **MOOD SUPPORT RESOURCES:**
• SAMHSA National Helpline: 1-800-662-4357
• NAMI Helpline: 1-800-950-NAMI (6264)
• Consider reaching out to a mental health professional
• Small steps forward still count as progress''';
    }
    
    // General mental wellness resources
    return '''$response

🌱 **GENERAL WELLNESS RESOURCES:**
• Practice self-compassion
• Maintain regular sleep schedule
• Engage in physical activity you enjoy
• Connect with supportive people
• Consider professional mental health support when needed''';
  }

  /// Log conversation to Firestore
  Future<void> _logConversation(String userId, String userMessage, String botResponse) async {
    try {
      await _firestoreInstance
          .collection('users')
          .doc(userId)
          .collection('midmate_conversations')
          .add({
        'user_message': userMessage,
        'bot_response': botResponse,
        'timestamp': FieldValue.serverTimestamp(),
        'assistant_type': 'midmate_assistant',
        'model_used': 'gemini-pro',
      });
    } catch (e) {
      print('Error logging conversation: $e');
    }
  }

  /// Generate fallback response when AI is unavailable
  String _generateFallbackResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();
    
    // Enhanced fallback responses with more variety
    if (lowerMessage.contains('stress') || lowerMessage.contains('anxious') || lowerMessage.contains('overwhelm')) {
      return '''I understand you're feeling stressed or anxious right now. Here are some grounding techniques that might help:

• Take 5 slow, deep breaths (try the 4-7-8 technique)
• Focus on 5 things you can see, 4 you can touch, 3 you can hear, 2 you can smell, 1 you can taste
• Try progressive muscle relaxation
• Consider talking to someone you trust
• Take a short walk or do light stretching

Remember, these feelings are temporary and you're not alone. I'm here to support you through this.''';
    }
    
    if (lowerMessage.contains('sad') || lowerMessage.contains('depressed') || lowerMessage.contains('hopeless')) {
      return '''I hear that you're going through a difficult time. Your feelings are valid and important.

Some gentle suggestions:
• Reach out to a trusted friend or family member
• Try to maintain basic self-care routines
• Consider professional counseling support
• Small steps forward still count as progress
• Practice self-compassion - treat yourself with the kindness you'd show a friend

You deserve care and support during this time. Would you like me to suggest some specific coping strategies?''';
    }
    
    if (lowerMessage.contains('sleep') || lowerMessage.contains('tired') || lowerMessage.contains('insomnia')) {
      return '''Sleep difficulties can significantly impact mental wellness. Here are some sleep hygiene tips:

• Keep a consistent sleep schedule
• Create a relaxing bedtime routine
• Limit screen time 1 hour before bed
• Keep your bedroom cool and comfortable
• Avoid caffeine late in the day
• Try relaxation techniques like deep breathing

If sleep problems persist, consider consulting a healthcare provider. Quality sleep is crucial for mental health.''';
    }
    
    if (lowerMessage.contains('hello') || lowerMessage.contains('hi') || lowerMessage.contains('hey')) {
      return '''Hello! I'm MindMate, your AI mental health companion. I'm here to provide support, guidance, and evidence-based strategies for your wellness journey.

I can help you with:
• Emotional support and validation
• Stress management techniques
• Coping strategies for difficult feelings
• Mental wellness resources
• Crisis support when needed

What's on your mind today? I'm listening and here to help.''';
    }
    
    // General supportive response
    return '''Thank you for sharing that with me. I'm here to listen and support you. While I can offer general wellness suggestions, I encourage you to:

• Connect with trusted friends or family
• Maintain healthy routines when possible
• Consider professional mental health support
• Practice self-compassion during difficult times
• Try mindfulness or grounding exercises

Your mental wellness matters, and support is available. Remember, seeking help is a sign of strength, not weakness.

Is there something specific you'd like to talk about or work on today?''';
  }

  /// Get conversation history for a user
  Future<List<Map<String, dynamic>>> getConversationHistory(String userId) async {
    try {
      final snapshot = await _firestoreInstance
          .collection('users')
          .doc(userId)
          .collection('midmate_conversations')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Convert Firestore Timestamp to DateTime
        final timestamp = data['timestamp'];
        DateTime convertedTimestamp;
        
        if (timestamp is Timestamp) {
          convertedTimestamp = timestamp.toDate();
        } else if (timestamp is DateTime) {
          convertedTimestamp = timestamp;
        } else {
          convertedTimestamp = DateTime.now();
        }
        
        return {
          'user_message': data['user_message'],
          'bot_response': data['bot_response'],
          'timestamp': convertedTimestamp,
          'id': doc.id,
        };
      }).toList();
    } catch (e) {
      print('Error getting conversation history: $e');
      return [];
    }
  }

  /// Clear conversation history
  Future<void> clearConversationHistory(String userId) async {
    try {
      final snapshot = await _firestoreInstance
          .collection('users')
          .doc(userId)
          .collection('midmate_conversations')
          .get();

      final batch = _firestoreInstance.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print('Error clearing conversation history: $e');
    }
  }

  /// Check if the assistant is properly configured
  bool isProperlyConfigured() {
    return ApiKeys.geminiKey.isNotEmpty &&
           ApiKeys.geminiKey != 'YOUR_GEMINI_API_KEY_HERE';
  }

  /// Get default emotion analysis response
  Map<String, dynamic> _getDefaultEmotionAnalysis() {
    return {
      'success': false,
      'data': {
        'primary_emotion': 'neutral',
        'secondary_emotions': [],
        'intensity': 5,
        'confidence': 6,
        'triggers': [],
        'recommendations': ['Practice self-compassion and consider talking to someone supportive'],
      },
    };
  }

  /// Get enhanced emotion analysis based on keywords
  Map<String, dynamic> _getEnhancedEmotionAnalysis(String userInput) {
    final lowerInput = userInput.toLowerCase();
    String primaryEmotion = 'neutral';
    List<String> secondaryEmotions = [];
    int intensity = 5;
    List<String> triggers = [];
    List<String> recommendations = [];

    // Detect emotions based on keywords
    if (lowerInput.contains('happy') || lowerInput.contains('joy') || lowerInput.contains('excited') || lowerInput.contains('great')) {
      primaryEmotion = 'happy';
      intensity = 7;
      recommendations.addAll(['Celebrate these positive feelings', 'Share your joy with others']);
    } else if (lowerInput.contains('sad') || lowerInput.contains('depressed') || lowerInput.contains('down') || lowerInput.contains('blue')) {
      primaryEmotion = 'sad';
      intensity = 8;
      triggers.addAll(['low mood', 'negative thoughts']);
      recommendations.addAll(['Reach out to supportive friends', 'Consider professional counseling']);
    } else if (lowerInput.contains('anxious') || lowerInput.contains('worried') || lowerInput.contains('nervous') || lowerInput.contains('panic')) {
      primaryEmotion = 'anxious';
      intensity = 8;
      triggers.addAll(['uncertainty', 'future concerns']);
      recommendations.addAll(['Practice deep breathing', 'Grounding exercises']);
    } else if (lowerInput.contains('angry') || lowerInput.contains('frustrated') || lowerInput.contains('mad') || lowerInput.contains('irritated')) {
      primaryEmotion = 'angry';
      intensity = 7;
      triggers.addAll(['feeling unheard', 'unmet expectations']);
      recommendations.addAll(['Take a timeout', 'Express feelings constructively']);
    } else if (lowerInput.contains('tired') || lowerInput.contains('exhausted') || lowerInput.contains('drained') || lowerInput.contains('fatigue')) {
      primaryEmotion = 'tired';
      intensity = 6;
      triggers.addAll(['lack of rest', 'high energy demands']);
      recommendations.addAll(['Prioritize sleep', 'Rest and recharge']);
    }

    return {
      'success': true,
      'data': {
        'primary_emotion': primaryEmotion,
        'secondary_emotions': secondaryEmotions,
        'intensity': intensity,
        'confidence': 7,
        'triggers': triggers,
        'recommendations': recommendations,
      },
    };
  }

  /// Get default stress analysis response
  Map<String, dynamic> _getDefaultStressAnalysis() {
    return {
      'success': false,
      'data': {
        'stress_level': 5,
        'stress_indicators': [],
        'confidence': 6,
        'triggers': [],
        'management_strategies': [
          'Deep breathing exercises',
          'Progressive muscle relaxation',
          'Regular physical activity',
          'Adequate sleep hygiene'
        ],
        'warning_signs': [],
      },
    };
  }

  /// Get enhanced stress analysis based on keywords
  Map<String, dynamic> _getEnhancedStressAnalysis(String userInput) {
    final lowerInput = userInput.toLowerCase();
    int stressLevel = 5;
    List<String> stressIndicators = [];
    List<String> triggers = [];
    List<String> strategies = [
      'Deep breathing exercises',
      'Progressive muscle relaxation',
      'Regular physical activity',
      'Adequate sleep hygiene'
    ];
    List<String> warningSigns = [];

    // Detect stress based on keywords
    if (lowerInput.contains('overwhelmed') || lowerInput.contains('pressure') || lowerInput.contains('deadline') || lowerInput.contains('burden')) {
      stressLevel = 8;
      stressIndicators.addAll(['feeling overwhelmed', 'high pressure']);
      triggers.addAll(['work demands', 'time pressure']);
      strategies.addAll(['Time management', 'Priority setting']);
    } else if (lowerInput.contains('busy') || lowerInput.contains('lot to do') || lowerInput.contains('juggling') || lowerInput.contains('multitasking')) {
      stressLevel = 6;
      stressIndicators.addAll(['busy schedule', 'many responsibilities']);
      triggers.addAll(['high workload', 'multiple commitments']);
      strategies.addAll(['Task prioritization', 'Delegation']);
    } else if (lowerInput.contains('challenged') || lowerInput.contains('difficult') || lowerInput.contains('hard') || lowerInput.contains('struggling')) {
      stressLevel = 7;
      stressIndicators.addAll(['facing challenges', 'difficulty coping']);
      triggers.addAll(['complex situations', 'problem-solving demands']);
      strategies.addAll(['Problem-solving skills', 'Seeking support']);
    }

    // Check for warning signs
    if (stressLevel >= 8) {
      warningSigns.addAll(['High stress levels', 'Risk of burnout']);
    }

    return {
      'success': true,
      'data': {
        'stress_level': stressLevel,
        'stress_indicators': stressIndicators,
        'confidence': 7,
        'triggers': triggers,
        'management_strategies': strategies,
        'warning_signs': warningSigns,
      },
    };
  }
}