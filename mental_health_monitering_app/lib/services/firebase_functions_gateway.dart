// Firebase Functions API Gateway Service
import 'package:cloud_functions/cloud_functions.dart';

class FirebaseFunctionsGateway {
  static final FirebaseFunctions _functions = FirebaseFunctions.instance;
  
  // Initialize with your region
  static void initialize() {
    _functions.useFunctionsEmulator('localhost', 5001); // For local testing
    // For production, remove the emulator line above
  }

  /// Generate content through Firebase Functions proxy
  static Future<Map<String, dynamic>> generateContent({
    required String prompt,
    String model = 'models/gemini-pro',
  }) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('geminiProxy');
      
      final response = await callable.call({
        'prompt': prompt,
        'model': model,
      });

      return {
        'success': true,
        'data': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Analyze emotions through Firebase Functions
  static Future<Map<String, dynamic>> analyzeEmotions(String text) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('api');
      
      final response = await callable.call({
        'method': 'POST',
        'path': '/gemini/analyze-emotions',
        'data': {'text': text},
      });

      return {
        'success': true,
        'data': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Analyze stress through Firebase Functions
  static Future<Map<String, dynamic>> analyzeStress(String text) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('api');
      
      final response = await callable.call({
        'method': 'POST',
        'path': '/gemini/analyze-stress',
        'data': {'text': text},
      });

      return {
        'success': true,
        'data': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Health check for the API gateway
  static Future<Map<String, dynamic>> healthCheck() async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('healthCheck');
      
      final response = await callable.call({});

      return {
        'success': true,
        'data': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}

/// Alternative HTTP-based implementation for direct API calls
class FirebaseHttpGateway {
  
  /// Generate content using HTTP calls to Firebase Functions
  static Future<Map<String, dynamic>> generateContent({
    required String prompt,
    String model = 'models/gemini-pro',
  }) async {
    try {
      // This would use http package to call the Firebase Function endpoint
      // Implementation depends on your specific Firebase project ID
      
      return {
        'success': true,
        'data': {'message': 'Implementation pending - use Cloud Functions callable instead'},
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}