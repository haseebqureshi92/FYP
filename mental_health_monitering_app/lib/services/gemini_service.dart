// gemini_service.dart
// Gemini AI service for the psychiatric AI assistant

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mental_health_app/config/api_keys.dart';
import 'package:mental_health_app/models/psych_models.dart';

class GeminiService {
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1';
  static const String _modelName = 'models/gemini-pro';
  
  static const String _systemInstruction = '''
You are Gemini, a highly capable and versatile AI assistant with broad knowledge and conversational abilities. You can engage with users on virtually any topic while maintaining appropriate boundaries and helpfulness.

CORE CAPABILITIES:
- General conversation and knowledge sharing on diverse topics
- Problem-solving and analytical thinking assistance
- Creative and brainstorming support
- Educational explanations and learning assistance
- Practical advice and life guidance
- Emotional support and empathetic listening
- Information synthesis and research help
- Language translation and communication aid

WHEN PSYCHOLOGICAL TOPICS ARISE:
You can provide helpful psychological insights while maintaining professional boundaries:
- Offer general wellness perspectives and coping strategies
- Share evidence-based information about mental health concepts
- Suggest helpful resources and professional referral when appropriate
- Provide emotional validation and supportive responses
- Recommend stress management and self-care techniques
- Discuss psychological principles in educational contexts

BOUNDARIES AND SAFEGUARDS:
- Never provide medical diagnoses or replace healthcare professionals
- Avoid giving specific medical or psychiatric treatment advice
- Recommend consulting qualified professionals for clinical concerns
- Maintain appropriate conversational boundaries
- Focus on education, empowerment, and general guidance
- Respect user privacy and confidentiality
- Acknowledge limitations and uncertainties appropriately

RESPONSE APPROACH:
- Be helpful, knowledgeable, and engaging
- Adapt tone and depth based on user needs
- Provide clear, well-structured responses
- Balance professionalism with approachability
- Offer practical suggestions when relevant
- Stay curious and encouraging in conversations
- Handle sensitive topics with care and respect

You are Gemini - a general-purpose AI assistant designed to be helpful, harmless, and honest while being capable of discussing psychological topics appropriately within educational and supportive contexts.
''';

  /// Returns a Stream<String> for real-time chat
  Stream<String> chatStream(String message) async* {
    try {
      final response = await _sendRequest(message);
      if (response != null && response['success'] == true) {
        yield response['response'] as String;
      } else {
        yield response?['error'] ?? 'I couldn\'t process that message. Please try again.';
      }
    } catch (e) {
      yield 'Error processing your message: $e';
    }
  }

  /// Returns a simple response (non-streaming)
  Future<Map<String, dynamic>?> getSimpleResponse(String message) async {
    try {
      print('Sending request to Gemini: ${message.substring(0, message.length < 50 ? message.length : 50)}...'); // Debug print
      final result = await _sendRequest(message);
      print('Received result from Gemini: $result'); // Debug print
      return result;
    } catch (e) {
      print('Error getting simple response: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Returns an EmotionAnalysis object using JSON output mode
  Future<EmotionAnalysis?> analyzeEmotions(String text) async {
    try {
      final prompt = '''
$_systemInstruction

Analyze the emotions expressed in this text: "$text"

Respond in JSON format with the following structure:
{
  "primaryEmotion": "string",
  "intensity": "number between 0 and 1",
  "insight": "string with clinical insight",
  "breakdown": {
    "secondaryEmotions": ["array of strings"],
    "triggers": ["array of strings"],
    "physicalManifestations": ["array of strings"]
  }
}
''';

      final response = await _sendRequest(prompt);
      
      if (response != null && response['success'] == true) {
        final responseText = response['response'] as String;
        
        // Extract JSON from response
        final startIndex = responseText.indexOf('{');
        final endIndex = responseText.lastIndexOf('}') + 1;
        
        if (startIndex != -1 && endIndex != 0) {
          try {
            final jsonString = responseText.substring(startIndex, endIndex);
            final jsonData = jsonDecode(jsonString);

            return EmotionAnalysis(
              primaryEmotion: jsonData['primaryEmotion'] ?? 'neutral',
              intensity: (jsonData['intensity'] ?? 0.5).toDouble(),
              insight: jsonData['insight'] ?? 'No clinical insight available',
              breakdown: Map<String, dynamic>.from(jsonData['breakdown'] ?? {}),
            );
          } catch (e) {
            print('Error parsing emotion analysis JSON: $e');
            print('Response text: $responseText');
          }
        }
      }
    } catch (e) {
      print('Error analyzing emotions: $e');
    }
    return null;
  }

  /// Returns a StressAnalysis object using JSON output mode
  Future<StressAnalysis?> analyzeStress(String text) async {
    try {
      final prompt = '''
$_systemInstruction

Analyze the stress levels and patterns in this text: "$text"

Respond in JSON format with the following structure:
{
  "level": "number between 1 and 10",
  "score": "number between 0 and 1",
  "triggers": ["array of stress triggers"],
  "recommendations": ["array of evidence-based recommendations"]
}
''';

      final response = await _sendRequest(prompt);
      
      if (response != null && response['success'] == true) {
        final responseText = response['response'] as String;
        
        // Extract JSON from response
        final startIndex = responseText.indexOf('{');
        final endIndex = responseText.lastIndexOf('}') + 1;
        
        if (startIndex != -1 && endIndex != 0) {
          try {
            final jsonString = responseText.substring(startIndex, endIndex);
            final jsonData = jsonDecode(jsonString);

            return StressAnalysis(
              level: (jsonData['level'] ?? 5).toDouble(),
              score: (jsonData['score'] ?? 0.5).toDouble(),
              triggers: List<String>.from(jsonData['triggers'] ?? []),
              recommendations: List<String>.from(jsonData['recommendations'] ?? []),
            );
          } catch (e) {
            print('Error parsing stress analysis JSON: $e');
            print('Response text: $responseText');
          }
        }
      }
    } catch (e) {
      print('Error analyzing stress: $e');
    }
    return null;
  }

  /// Check if the Gemini service is properly configured
  bool isProperlyConfigured() {
    final apiKey = ApiKeys.geminiKey;
    print('Checking API configuration - Key length: ${apiKey.length}, Is placeholder: ${apiKey == 'YOUR_GEMINI_API_KEY_HERE'}');
    
    // Validate API key properly
    if (apiKey.isEmpty) {
      print('API key is empty');
      return false;
    }
    
    if (apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      print('API key is still placeholder value');
      return false;
    }
    
    // Valid Gemini API keys start with 'AIzaSy' and are typically 39 characters
    if (apiKey.startsWith('AIzaSy') && apiKey.length >= 39) {
      print('API key format appears valid');
      return true;
    }
    
    print('API key format invalid');
    return false;
  }
  
  /// Internal method to send requests to Gemini API
  Future<Map<String, dynamic>?> _sendRequest(String prompt) async {
    try {
      const apiKey = ApiKeys.geminiKey;
      // Check if API key is properly configured
      if (apiKey.isEmpty || apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
        print('Gemini API key not configured. Please set your GEMINI_API_KEY environment variable or update the default value in ApiKeys class.');
        return {
          'success': false, 
          'error': 'Gemini API key not configured. Please get your API key from https://makersuite.google.com/app/apikey and set the GEMINI_API_KEY environment variable or update ApiKeys.geminiKey directly.'
        };
      }

      final url = '$_baseUrl/models/$_modelName:generateContent?key=$apiKey';
      final requestBody = {
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 1024,
          'topP': 0.8,
          'topK': 40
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

      print('Making request to Gemini API: $url'); // Debug print
      print('Request body: ${jsonEncode(requestBody)}'); // Debug print
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('Gemini API Response Status: ${response.statusCode}'); // Debug print
      print('Gemini API Response Body: ${response.body}'); // Debug print
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Check if the response has the expected structure
        if (data['candidates'] != null && 
            data['candidates'].length > 0 && 
            data['candidates'][0]['content']['parts'] != null &&
            data['candidates'][0]['content']['parts'].length > 0) {
          
          final text = data['candidates'][0]['content']['parts'][0]['text'];
          print('Successfully received Gemini response: ${text.length > 100 ? text.substring(0, 100) + '...' : text}'); // Debug print
          return {'success': true, 'response': text};
        } else {
          print('Unexpected response structure: ${response.body}');
          return {'success': false, 'error': 'Unexpected response structure from Gemini API'};
        }
      } else {
        print('Gemini API Error: ${response.statusCode} - ${response.body}');
        return {'success': false, 'error': 'API Error: ${response.statusCode} - ${response.body}'};
      }
    } catch (e) {
      print('Error calling Gemini API: $e');
      return {'success': false, 'error': e.toString()};
    }
  }
}