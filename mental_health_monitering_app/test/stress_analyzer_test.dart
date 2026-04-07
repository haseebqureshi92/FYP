import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_app/services/pro_ai_service.dart';

void main() {
  group('StressMLService Tests', () {
    test('analyzeStress returns enhanced data structure', () async {
      const input = "I am feeling overwhelmed with work deadlines and family responsibilities";
      final result = await ProAIService.analyzeStress(input);
      
      // Verify basic structure
      expect(result, contains('stressLevel'));
      expect(result, contains('stressCategory'));
      expect(result, contains('triggers'));
      expect(result, contains('recommendations'));
      expect(result, contains('confidence'));
      expect(result, contains('detailedAssessment'));
      expect(result, contains('mlEnhanced'));
      expect(result, contains('mlDetails'));
      
      // Verify data types
      expect(result['stressLevel'], isA<double>());
      expect(result['stressCategory'], isA<String>());
      expect(result['triggers'], isA<List>());
      expect(result['recommendations'], isA<List>());
      expect(result['confidence'], isA<double>());
      expect(result['detailedAssessment'], isA<String>());
      expect(result['mlEnhanced'], isA<bool>());
      
      // Verify stress level is within expected range
      expect(result['stressLevel'], greaterThanOrEqualTo(0));
      expect(result['stressLevel'], lessThanOrEqualTo(100));
      
      // Verify detailed assessment is not empty
      expect(result['detailedAssessment'], isNotEmpty);
      
      // Verify ML enhancement is true
      expect(result['mlEnhanced'], true);
    });
    
    test('analyzeStress identifies correct triggers', () async {
      const input = "My job has been very stressful lately with constant deadlines";
      final result = await ProAIService.analyzeStress(input);
      
      expect(result['triggers'], isA<List>());
      final triggers = result['triggers'] as List;
      expect(triggers, contains('Work-related stress'));
    });
    
    test('analyzeStress returns appropriate recommendations', () async {
      const input = "I am anxious about my upcoming exams and feel stressed";
      final result = await ProAIService.analyzeStress(input);
      
      expect(result['recommendations'], isA<List>());
      final recommendations = result['recommendations'] as List;
      expect(recommendations, isNotEmpty);
      expect(recommendations[0], isA<String>());
    });
    
    test('analyzeStress handles low stress input', () async {
      const input = "I am feeling quite relaxed today with no major concerns";
      final result = await ProAIService.analyzeStress(input);
      
      // Since ML model may vary, check that it's in appropriate range
      expect(result['stressLevel'], greaterThanOrEqualTo(0));
      expect(result['stressLevel'], lessThanOrEqualTo(100));
      
      // Check if it's low or moderate stress category
      final category = result['stressCategory'] as String;
      expect(['Low Stress', 'Moderate Stress'], contains(category));
    });
    
    test('analyzeStress handles high stress input', () async {
      const input = "I am completely overwhelmed and stressed out with everything going wrong";
      final result = await ProAIService.analyzeStress(input);
      
      // Since ML model may vary, check that it's in appropriate range
      expect(result['stressLevel'], greaterThanOrEqualTo(0));
      expect(result['stressLevel'], lessThanOrEqualTo(100));
      
      // Check if it's moderate or high stress category
      final category = result['stressCategory'] as String;
      expect(['Moderate Stress', 'High Stress'], contains(category));
    });
    
    test('analyzeStress detailed assessment contains clinical information', () async {
      const input = "I feel stressed about my relationships and work";
      final result = await ProAIService.analyzeStress(input);
      
      final detailedAssessment = result['detailedAssessment'] as String;
      expect(detailedAssessment, contains('Stress'));
      expect(detailedAssessment, contains('Clinical'));
      expect(detailedAssessment, contains('Recommendations'));
    });
  });
}