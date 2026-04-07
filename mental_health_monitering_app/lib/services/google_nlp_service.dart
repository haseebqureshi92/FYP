// Google Cloud Natural Language API Service for enhanced sentiment analysis
// This service provides more accurate sentiment analysis using Google's pre-trained models

import 'dart:convert';
import 'package:http/http.dart' as http;

class GoogleNLPService {
  static const String _apiKey = String.fromEnvironment('GOOGLE_CLOUD_API_KEY', defaultValue: ''); // Replace with your actual API key
  static const String _apiUrl = 'https://language.googleapis.com/v1/documents:analyzeSentiment';
  
  // Alternative implementation using HTTP requests directly
  static Future<Map<String, dynamic>> analyzeSentiment(String text) async {
    try {
      // Skip if text is empty
      if (text.trim().isEmpty) {
        return _getDefaultResponse();
      }
      
      // Check if API key is configured
      if (_apiKey.isEmpty || _apiKey == '') {
        // Log Google NLP API key not configured for debugging purposes but avoid print in production
        // print('Google NLP API key not configured. Using fallback response.');
        return _getDefaultResponse();
      }
      
      // Prepare the request body
      final requestBody = {
        'document': {
          'type': 'PLAIN_TEXT',
          'content': text,
        },
        'encodingType': 'UTF8',
      };
      
      // Make the API request
      final response = await http.post(
        Uri.parse('$_apiUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );
      
      // Check if request was successful
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return _parseSentimentResponse(responseData);
      } else {
        // If API call fails, fall back to rule-based analysis
        // Log Google NLP API error for debugging purposes but avoid print in production
        // print('Google NLP API error: ${response.statusCode}');
        return _getDefaultResponse();
      }
    } catch (e) {
      // If any error occurs, fall back to rule-based analysis
      // Log error in Google NLP Service for debugging purposes but avoid print in production
      // print('Error in Google NLP Service: $e');
      return _getDefaultResponse();
    }
  }
  
  // Parse the sentiment response from Google NLP API
  static Map<String, dynamic> _parseSentimentResponse(Map<String, dynamic> response) {
    try {
      final documentSentiment = response['documentSentiment'];
      final score = (documentSentiment['score'] as num?)?.toDouble() ?? 0.0;
      final magnitude = (documentSentiment['magnitude'] as num?)?.toDouble() ?? 0.0;
      
      // Determine dominant emotion based on score
      String dominantEmotion;
      String intensity;
      
      if (score > 0.5) {
        dominantEmotion = 'very positive';
        intensity = magnitude > 2.0 ? 'high' : 'moderate';
      } else if (score > 0.1) {
        dominantEmotion = 'positive';
        intensity = magnitude > 2.0 ? 'high' : 'moderate';
      } else if (score < -0.5) {
        dominantEmotion = 'very negative';
        intensity = magnitude > 2.0 ? 'high' : 'moderate';
      } else if (score < -0.1) {
        dominantEmotion = 'negative';
        intensity = magnitude > 2.0 ? 'high' : 'moderate';
      } else {
        dominantEmotion = 'neutral';
        intensity = magnitude > 1.0 ? 'high' : 'low';
      }
      
      // Confidence calculation based on magnitude
      final confidence = (magnitude / 5.0).clamp(0.0, 1.0);
      
      return {
        'score': (score + 1) / 2, // Normalize to 0-1 range
        'magnitude': magnitude,
        'dominantEmotion': dominantEmotion,
        'intensity': intensity,
        'confidence': confidence,
        'source': 'google_nlp',
      };
    } catch (e) {
      // Log error parsing Google NLP response for debugging purposes but avoid print in production
      // print('Error parsing Google NLP response: $e');
      return _getDefaultResponse();
    }
  }
  
  // Default response when API is not available
  static Map<String, dynamic> _getDefaultResponse() {
    return {
      'score': 0.5,
      'magnitude': 0.0,
      'dominantEmotion': 'neutral',
      'intensity': 'low',
      'confidence': 0.0,
      'source': 'default',
    };
  }
}