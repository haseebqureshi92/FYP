import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_app/services/pro_ai_service.dart';

void main() {
  group('Enhanced ProAIService Tests', () {
    test('ProAIService predictEmotion returns enhanced data structure', () async {
      const situation = "I feel really happy today because I got a promotion!";
      final result = await ProAIService.predictEmotion(situation);
      
      // Verify basic structure
      expect(result, contains('predictedEmotion'));
      expect(result, contains('confidence'));
      expect(result, contains('relatedEmotions'));
      expect(result, contains('copingStrategies'));
      
      // Verify enhanced structure
      expect(result, contains('intensity'));
      expect(result, contains('subcategories'));
      expect(result, contains('insights'));
      expect(result, contains('contextualFactors'));
      
      // Verify types
      expect(result['predictedEmotion'], isA<String>());
      expect(result['confidence'], isA<double>());
      expect(result['relatedEmotions'], isA<List>());
      expect(result['copingStrategies'], isA<List>());
      expect(result['intensity'], isA<String>());
      expect(result['subcategories'], isA<List>());
      expect(result['insights'], isA<String>());
      expect(result['contextualFactors'], isA<Map>());
      
      // Verify values make sense
      expect(result['predictedEmotion'], isNotNull);
      expect(result['confidence'], greaterThan(0.0));
      expect(result['confidence'], lessThanOrEqualTo(1.0));
      expect(result['intensity'], isNotNull);
      expect(result['subcategories'], isNot(isEmpty));
      expect(result['insights'], isNotNull);
      expect(result['insights'], isNot(isEmpty));
    });

    test('ProAIService predictEmotion handles different emotional situations', () async {
      final testCases = [
        {'situation': "I am extremely anxious about my upcoming exam", 'expectedEmotion': 'Anxious'},
        {'situation': "I am so angry that my car broke down", 'expectedEmotion': 'Angry'},
        {'situation': "I feel sad because my pet passed away", 'expectedEmotion': 'Sad'},
        {'situation': "I am feeling calm and peaceful in nature", 'expectedEmotion': 'Calm'},
      ];

      for (final testCase in testCases) {
        final result = await ProAIService.predictEmotion(testCase['situation']!);
        expect(result['predictedEmotion'], isNotNull);
        
        // Verify enhanced properties exist
        expect(result, contains('intensity'));
        expect(result, contains('subcategories'));
        expect(result, contains('insights'));
        expect(result, contains('contextualFactors'));
      }
    });

    test('ProAIService handles empty situation gracefully', () async {
      final result = await ProAIService.predictEmotion('');
      
      expect(result['predictedEmotion'], isNotNull);
      expect(result['confidence'], isA<double>());
      expect(result['relatedEmotions'], isA<List>());
      expect(result['copingStrategies'], isA<List>());
      
      // Enhanced properties should also be present
      expect(result['intensity'], isA<String>());
      expect(result['subcategories'], isA<List>());
      expect(result['insights'], isA<String>());
      expect(result['contextualFactors'], isA<Map>());
    });
  });
}