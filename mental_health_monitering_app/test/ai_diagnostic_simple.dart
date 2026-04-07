
import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_app/services/self_training_ai_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AI Service Diagnostics', () {
    test('SelfTrainingAIService returns defaults for empty data', () async {
      // 1. Initialize SharedPreferences with empty values
      SharedPreferences.setMockInitialValues({});
      
      final service = SelfTrainingAIService();
      await service.initialize();
      
      // 2. Predict without training
      final moodPrediction = await service.predictMood();
      print('Mood Prediction (Empty): $moodPrediction');
      
      final wellnessPrediction = await service.predictWellness();
      print('Wellness Prediction (Empty): $wellnessPrediction');
      
      // 3. Verify defaults
      expect(moodPrediction['predictedMood'], 3.0, reason: 'Should default to Neutral (3.0)');
      expect(wellnessPrediction['wellnessScore'], 50.0, reason: 'Should default to 50.0');
    });
    
    test('ProAIService rule-based fallback works', () {
       // We can test this if we import ProAIService, ensuring it doesn't crash
    });
  });
}
