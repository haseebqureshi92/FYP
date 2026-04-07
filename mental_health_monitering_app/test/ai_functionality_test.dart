// Test to verify AI functionality is working properly
import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_app/services/ai_service.dart';
import 'package:mental_health_app/services/enhanced_ai_service.dart';
import 'package:mental_health_app/services/pro_ai_service.dart';
import 'package:mental_health_app/services/advanced_ai_service.dart';

void main() {
  group('AI Functionality Tests', () {
    test('AIService basic functionality', () {
      // Test sentiment analysis
      final sentimentResult = AIService.analyzeSentiment('I am feeling happy today');
      expect(sentimentResult, contains('sentiment'));
      expect(sentimentResult, contains('score'));
      
      // Test chatbot response
      final chatResponse = AIService.generateChatbotResponse('Hello');
      expect(chatResponse, isNotEmpty);
      
      // Test insight generation
      final moodHistory = [{'mood': 4, 'timestamp': DateTime.now()}];
      final journalEntries = [{'content': 'I had a great day'}];
      final insight = AIService.generateInsight(moodHistory, journalEntries);
      expect(insight, isNotEmpty);
      
      // Test mood prediction
      final prediction = AIService.predictMood(moodHistory);
      expect(prediction, contains('prediction'));
      
      // Test pattern analysis
      final patterns = AIService.analyzePatterns(moodHistory);
      expect(patterns, contains('hasPatterns'));
    });

    test('EnhancedAIService basic functionality', () {
      // Test sentiment analysis
      final sentimentResult = EnhancedAIService.analyzeSentiment('I am feeling anxious');
      expect(sentimentResult, contains('sentiment'));
      expect(sentimentResult, contains('score'));
      
      // Test chatbot response
      final chatResponse = EnhancedAIService.generateChatbotResponse('I need help', null);
      expect(chatResponse, isNotEmpty);
      
      // Test insight generation
      final moodHistory = [{'mood': 3, 'timestamp': DateTime.now()}];
      final insight = EnhancedAIService.generateInsight(moodHistory);
      expect(insight, isNotEmpty);
      
      // Test mood prediction
      final activityData = <Map<String, dynamic>>[];
      final userProfile = <String, dynamic>{};
      final prediction = EnhancedAIService.predictMood(moodHistory, activityData, userProfile);
      expect(prediction, contains('predictedMood'));
      
      // Test pattern analysis
      final patterns = EnhancedAIService.analyzePatterns(moodHistory);
      expect(patterns, contains('hasPatterns'));
    });

    test('AdvancedAIService basic functionality', () {
      // Test mental health trend prediction
      final userData = [
        {'mood': 4, 'sleepHours': 7, 'stressLevel': 2, 'activityLevel': 4}
      ];
      final prediction = AdvancedAIService.predictMentalHealthTrends(userData);
      expect(prediction, contains('prediction'));
      expect(prediction, contains('confidence'));
      
      // Test pattern analysis
      final patterns = AdvancedAIService.analyzeMentalHealthPatterns(userData);
      expect(patterns, contains('patterns'));
      expect(patterns, contains('insights'));
      
      // Test crisis risk assessment
      final recentData = [
        {'mood': 2, 'sleepHours': 4, 'stressLevel': 4, 'activityLevel': 2}
      ];
      final riskAssessment = AdvancedAIService.assessCrisisRisk(recentData);
      expect(riskAssessment, contains('riskLevel'));
      expect(riskAssessment, contains('riskScore'));
    });

    test('ProAIService basic functionality', () async {
      // Test sentiment analysis
      final sentimentResult = await ProAIService.analyzeSentiment('I am very excited');
      expect(sentimentResult, contains('score'));
      expect(sentimentResult['score'] is double, true);
      expect(sentimentResult['dominantEmotion'] != null, true);
      
      // Test chatbot response
      final chatResponse = await ProAIService.generateChatbotResponse('I need support');
      expect(chatResponse, isNotEmpty);
      
      // Test deep emotion analysis
      final moodHistory = [{'mood': 4, 'timestamp': DateTime.now()}];
      final emotionAnalysis = await ProAIService.analyzeEmotionsDeeply('I am feeling grateful', moodHistory);
      expect(emotionAnalysis, contains('current'));
      expect(emotionAnalysis, contains('patterns'));
      expect(emotionAnalysis['current'] != null, true);
    });
  });
}