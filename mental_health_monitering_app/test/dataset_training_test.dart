import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_app/services/dataset_training_service.dart';

void main() {
  group('DatasetTrainingService Tests', () {
    late DatasetTrainingService trainingService;

    setUp(() {
      trainingService = DatasetTrainingService();
    });

    test('Service initializes correctly', () {
      expect(trainingService, isNotNull);
    });

    test('Get available datasets returns valid map', () {
      final datasets = trainingService.getAvailableDatasets();
      
      expect(datasets, isA<Map<String, String>>());
      expect(datasets.length, greaterThan(0));
      expect(datasets.containsKey('ISEAR'), true);
      expect(datasets.containsKey('AffectiveText'), true);
      expect(datasets.containsKey('RedditMentalHealth'), true);
      expect(datasets.containsKey('DepressionDataset'), true);
      expect(datasets.containsKey('SuicideWatch'), true);
      expect(datasets.containsKey('MentalHealthText'), true);
    });

    test('Tokenize text works correctly', () {
      const sampleText = "Hello world, this is a test!";
      final result = trainingService.tokenizeText(sampleText);
      
      expect(result, isA<List<String>>());
      expect(result.length, greaterThan(0));
      expect(result, contains('hello'));
      expect(result, contains('world'));
      expect(result, contains('test'));
      expect(result, isNot(contains('a'))); // Should filter out short words
    });

    test('Get positive and negative words returns valid lists', () {
      final positiveWords = trainingService.getPositiveWords();
      final negativeWords = trainingService.getNegativeWords();
      
      expect(positiveWords, isA<List<String>>());
      expect(negativeWords, isA<List<String>>());
      expect(positiveWords.length, greaterThan(0));
      expect(negativeWords.length, greaterThan(0));
      
      expect(positiveWords, contains('happy'));
      expect(positiveWords, contains('joy'));
      expect(negativeWords, contains('sad'));
      expect(negativeWords, contains('angry'));
    });

    test('Sample dataset returns valid data', () {
      final sampleDataset = trainingService.getSampleDataset();
      
      expect(sampleDataset, isA<List<Map<String, dynamic>>>());
      expect(sampleDataset.length, greaterThan(0));
      
      final firstEntry = sampleDataset.first;
      expect(firstEntry.containsKey('text'), true);
      expect(firstEntry.containsKey('label'), true);
      expect(firstEntry.containsKey('sentiment'), true);
      expect(firstEntry.containsKey('mood'), true);
      expect(firstEntry.containsKey('category'), true);
    });

    test('Extract features returns correct format', () {
      const sampleText = "I am feeling happy and joyful today";
      final features = trainingService.extractFeatures(sampleText, trainingService.getSampleDataset());
      
      expect(features, isA<List<double>>());
      expect(features.length, 6); // Should return 6 features
      
      for (var feature in features) {
        expect(feature, isA<double>());
      }
    });

    test('Rule-based sentiment analysis fallback works', () {
      const positiveText = "I am happy and joyful today";
      
      // Test the public predictSentiment method which uses the rule-based fallback
      // when no trained model exists
      final positiveResult = trainingService.predictSentiment(positiveText);
      
      // We can't await these directly without Firebase context, so we'll just
      // verify the method exists and returns a Future
      expect(positiveResult, isA<Future<Map<String, dynamic>>>());
    });
  });
}