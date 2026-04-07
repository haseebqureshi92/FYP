import 'package:mental_health_app/services/gemini_service.dart';

void main() async {
  print('Testing Gemini Service...');
  
  final geminiService = GeminiService();
  
  // Test basic functionality without making actual API calls
  print('Gemini service created successfully');
  
  // Try to get a simple response with an invalid API key to test error handling
  final response = await geminiService.getSimpleResponse('Hello');
  print('Response: $response');
  
  if (response != null && !response['success']) {
    print('Expected error received: ${response['error']}');
    print('This indicates the service is working but needs a valid API key');
  } else {
    print('Unexpected response: $response');
  }
}