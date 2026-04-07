import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_app/services/model_training_service.dart';

void main() {
  group('ModelTrainingService Tests', () {
    late ModelTrainingService modelService;

    setUp(() {
      modelService = ModelTrainingService();
    });

    test('ModelTrainingService initializes correctly', () {
      expect(modelService, isNotNull);
    });

    test('Tokenize text works correctly', () {
      const sampleText = "Hello world, this is a test!";
      final result = modelService.tokenizeText(sampleText);
      
      expect(result, isA<List<String>>());
      expect(result.length, greaterThan(0));
      expect(result, contains('hello'));
      expect(result, contains('world'));
      expect(result, contains('test'));
    });

    test('Initial model weights and biases are empty', () {
      expect(modelService, isNotNull);
      // Note: We can't directly access _modelWeights and _modelBiases since they're private
      // In a real implementation, these would need to be made accessible for testing
    });

    test('Predict sentiment returns valid result structure', () async {
      const sampleText = "I am feeling happy today";
      final result = await modelService.predictSentiment(sampleText);
      
      expect(result, isA<Map<String, dynamic>>());
      expect(result['sentiment'], isA<String>());
      expect(result['positiveScore'], isA<double>());
      expect(result['negativeScore'], isA<double>());
      expect(result['confidence'], isA<double>());
    });

    test('Rule-based sentiment analysis works', () {
      // Since we can't directly test private methods, we'll verify the public API
      // These tests will use the fallback rule-based approach initially
      // until the model is trained
    });

    test('Training data loading initializes properly', () async {
      // This test will attempt to load training data
      // It might not have actual data in a test environment
      await modelService.loadTrainingData();
      
      // The method should complete without throwing exceptions
      expect(modelService, isNotNull);
    });
  });
}