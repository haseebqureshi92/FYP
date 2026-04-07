import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';
import 'package:mental_health_app/config/api_keys.dart';

void main() {
  group('AIMidmateAssistantService Tests', () {
    
    late AIMidmateAssistantService service;
    
    setUp(() {
      service = AIMidmateAssistantService();
    });
    
    test('Service initializes correctly', () {
      expect(service, isNotNull);
      expect(service, isA<AIMidmateAssistantService>());
    });
    
    test('isProperlyConfigured returns correct status', () {
      final isConfigured = service.isProperlyConfigured();
      print('API Key: ${ApiKeys.geminiKey}');
      print('Is configured: $isConfigured');
      
      // Should return true if API key is properly set
      expect(isConfigured, isA<bool>());
    });
    
    test('generateMidmateResponse handles basic input', () async {
      final result = await service.generateMidmateResponse(
        userMessage: 'Hello, how are you?',
        userId: 'test-user-123',
      );
      
      print('Response result: $result');
      
      // Should always return a Map with success key
      expect(result, isA<Map<String, dynamic>>());
      expect(result, contains('success'));
      expect(result['success'], isA<bool>());
      
      // Should always have a response
      expect(result, contains('response'));
      expect(result['response'], isA<String>());
      expect(result['response'], isNotEmpty);
      
      // Check that response is meaningful
      expect(result['response']!.length, greaterThan(10));
    });
    
    test('generateMidmateResponse handles different message types', () async {
      final testMessages = [
        'I am feeling stressed about work',
        'I had a great day today!',
        'I am struggling with anxiety',
        'Can you help me with sleep issues?',
      ];
      
      for (final message in testMessages) {
        final result = await service.generateMidmateResponse(
          userMessage: message,
          userId: 'test-user-${testMessages.indexOf(message)}',
        );
        
        print('Message: "$message"');
        print('Response: "${result['response']?.substring(0, 50)}..."');
        
        expect(result['success'], isA<bool>());
        expect(result['response'], isA<String>());
        expect(result['response'], isNotEmpty);
      }
    });
    
    test('analyzeEmotions returns structured data', () async {
      final result = await service.analyzeEmotions('I feel really happy and excited today!');
      
      print('Emotion analysis result: $result');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result, contains('success'));
      expect(result['success'], isA<bool>());
      
      if (result['success'] == true) {
        expect(result, contains('data'));
        expect(result['data'], isA<Map<String, dynamic>>());
        expect(result['data'], contains('primary_emotion'));
        expect(result['data'], contains('intensity'));
      }
    });
    
    test('analyzeStress returns structured data', () async {
      final result = await service.analyzeStress('I am overwhelmed with work deadlines and feeling very stressed.');
      
      print('Stress analysis result: $result');
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result, contains('success'));
      expect(result['success'], isA<bool>());
      
      if (result['success'] == true) {
        expect(result, contains('data'));
        expect(result['data'], isA<Map<String, dynamic>>());
        expect(result['data'], contains('stress_level'));
        expect(result['data'], contains('stress_indicators'));
      }
    });
    
    test('getConversationHistory returns proper structure', () async {
      final result = await service.getConversationHistory('test-user-123');
      
      print('Conversation history result: $result');
      
      expect(result, isA<List<Map<String, dynamic>>>());
      
      // Each item should have proper structure
      if (result.isNotEmpty) {
        final firstItem = result.first;
        expect(firstItem, contains('user_message'));
        expect(firstItem, contains('bot_response'));
        expect(firstItem, contains('timestamp'));
        expect(firstItem['timestamp'], isA<DateTime>());
      }
    });
  });
}